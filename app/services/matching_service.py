from datetime import date
from decimal import Decimal
from math import asin, cos, radians, sin, sqrt

from sqlalchemy import exists, or_, select

from app.extensions.database import db
from app.models import Certificacion, Matching, PerfilCategoria, PerfilProfesional, Rol, Ubicacion, Usuario


class MatchingService:
    """Matching 60/20/20: compatibilidad, reputación y proximidad."""

    PESO_COMPATIBILIDAD = 0.60
    PESO_REPUTACION = 0.20
    PESO_PROXIMIDAD = 0.20

    @staticmethod
    def distancia_km(lat1, lon1, lat2, lon2):
        radio = 6371.0088
        lat1, lon1, lat2, lon2 = map(radians, map(float, (lat1, lon1, lat2, lon2)))
        dlat, dlon = lat2 - lat1, lon2 - lon1
        a = sin(dlat / 2) ** 2 + cos(lat1) * cos(lat2) * sin(dlon / 2) ** 2
        return 2 * radio * asin(sqrt(a))

    @staticmethod
    def _normalizar(valor):
        return max(0.0, min(1.0, float(valor or 0)))

    @classmethod
    def calcular_score(cls, similitud, reputacion, proximidad):
        return (cls._normalizar(similitud) * .60 + cls._normalizar(reputacion) * .20 + cls._normalizar(proximidad) * .20)

    @classmethod
    def buscar_prestadores(cls, embedding, categoria_id, ciudad, distrito=None,
                           latitud=None, longitud=None, servicio_id=None, limite=10):
        if (latitud is None) != (longitud is None):
            raise ValueError("La demanda debe incluir latitud y longitud juntas.")

        distancia_vector = PerfilProfesional.embedding.cosine_distance(embedding)
        servicio = None
        if servicio_id:
            from app.models import Servicio
            servicio = db.session.get(Servicio, servicio_id)
            if not servicio or not servicio.activo or servicio.categoria_id != categoria_id:
                raise ValueError("El servicio seleccionado no pertenece a la categoría indicada o está inactivo.")

        certificacion_valida = exists(select(Certificacion.id).where(
            Certificacion.perfil_id == PerfilProfesional.id,
            Certificacion.estado == "APROBADA",
            or_(Certificacion.fecha_vencimiento.is_(None), Certificacion.fecha_vencimiento >= date.today()),
        ))
        tiene_rol = or_(Usuario.rol == "PRESTADOR", Usuario.roles_rel.any(Rol.codigo == "PRESTADOR"))

        query = (db.session.query(PerfilProfesional, Usuario, Ubicacion, distancia_vector.label("distancia_vector"))
            .join(Usuario, Usuario.id == PerfilProfesional.usuario_id)
            .join(PerfilCategoria, PerfilCategoria.perfil_id == PerfilProfesional.id)
            .outerjoin(Ubicacion, (Ubicacion.perfil_id == PerfilProfesional.id) & (Ubicacion.activo.is_(True)))
            .filter(Usuario.activo.is_(True), tiene_rol,
                    PerfilProfesional.estado == "ACTIVO",
                    PerfilProfesional.embedding.isnot(None),
                    PerfilCategoria.categoria_id == categoria_id))

        # La certificación solo es obligatoria cuando el servicio la exige.
        if servicio and servicio.requiere_certificacion:
            query = query.filter(certificacion_valida)

        filas = query.order_by(distancia_vector.asc()).limit(500).all()
        candidatos = []
        ciudad_norm = (ciudad or "").strip()
        distrito_norm = (distrito or "").strip()

        for perfil, usuario, ubicacion, distancia_vector_value in filas:
            similitud = cls._normalizar(1.0 - float(distancia_vector_value))
            rating = float(perfil.puntuacion or 0)
            reputacion = cls._normalizar(rating / 5.0) if rating > 0 else 0.5
            distancia = None

            tiene_geo_prestador = (ubicacion is not None and ubicacion.latitud is not None and ubicacion.longitud is not None)
            if latitud is not None and tiene_geo_prestador:
                distancia = cls.distancia_km(latitud, longitud, ubicacion.latitud, ubicacion.longitud)
                radio = float(ubicacion.radio_atencion_km or 0)
                if radio > 0 and distancia > radio:
                    continue
                proximidad = cls._normalizar(1 - distancia / radio) if radio > 0 else 0.5
            else:
                # Fallback geográfico: ciudad/distrito cuando uno de los dos no tiene coordenadas.
                if (perfil.ciudad or "").strip().casefold() != ciudad_norm.casefold():
                    continue
                if distrito_norm and (perfil.distrito or "").strip().casefold() != distrito_norm.casefold():
                    continue
                proximidad = 0.5

            score = cls.calcular_score(similitud, reputacion, proximidad)
            candidatos.append({
                "perfil_id": perfil.id, "usuario_id": usuario.id,
                "nombre": "{} {}".format(usuario.nombres, usuario.apellidos).strip(),
                "descripcion": perfil.descripcion, "ciudad": perfil.ciudad, "distrito": perfil.distrito,
                "puntuacion": rating, "trabajos_completados": perfil.trabajos_completados or 0,
                "similitud": round(similitud, 6), "reputacion": round(reputacion, 6),
                "proximidad": round(proximidad, 6),
                "distancia_km": round(distancia, 3) if distancia is not None else None,
                "score": round(score, 6),
            })

        candidatos.sort(key=lambda x: x["score"], reverse=True)
        return candidatos[:max(1, min(50, int(limite)))]

    @classmethod
    def generar_matches(cls, demanda, limite=10):
        candidatos = cls.buscar_prestadores(
            embedding=demanda.embedding, categoria_id=demanda.categoria_id,
            ciudad=demanda.ciudad, distrito=demanda.distrito,
            latitud=demanda.latitud, longitud=demanda.longitud,
            servicio_id=demanda.servicio_id, limite=limite,
        )
        for item in candidatos:
            match = Matching.query.filter_by(demanda_id=demanda.id, perfil_id=item["perfil_id"]).first()
            if match is None:
                match = Matching(demanda_id=demanda.id, perfil_id=item["perfil_id"], estado="PENDIENTE")
                db.session.add(match)
            if match.estado in (None, "PENDIENTE", "NOTIFICADO"):
                match.similitud = Decimal(str(item["similitud"]))
                match.reputacion = Decimal(str(item["reputacion"]))
                match.proximidad = Decimal(str(item["proximidad"]))
                match.distancia_km = Decimal(str(item["distancia_km"])) if item["distancia_km"] is not None else None
                match.score = Decimal(str(item["score"]))
        return candidatos
