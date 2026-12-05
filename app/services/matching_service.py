from datetime import date
from decimal import Decimal
from math import asin, cos, radians, sin, sqrt
import unicodedata

from sqlalchemy import exists, or_, select

from app.extensions.database import db
from app.models import Certificacion, Matching, PerfilCategoria, PerfilProfesional, PerfilServicio, Rol, Ubicacion, Usuario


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

    @staticmethod
    def _texto_normalizado(valor):
        texto = unicodedata.normalize("NFKD", str(valor or ""))
        return "".join(c for c in texto if not unicodedata.combining(c)).strip().casefold()

    @classmethod
    def calcular_score(cls, similitud, reputacion, proximidad):
        return (cls._normalizar(similitud) * .60 + cls._normalizar(reputacion) * .20 + cls._normalizar(proximidad) * .20)

    @classmethod
    def buscar_prestadores(cls, embedding, categoria_id,excluir_usuario_id=None, ciudad=None, distrito=None,
                           latitud=None, longitud=None, servicio_id=None, limite=10,
                           departamento=None, provincia=None):
        if (latitud is None) != (longitud is None):
            raise ValueError("La demanda debe incluir latitud y longitud juntas.")

        # Los perfiles antiguos pueden haber sido creados sin embedding. Se completa
        # antes de consultar para no excluir prestadores activos que sí cumplen el resto.
        perfiles_sin_embedding = (
            db.session.query(PerfilProfesional)
            .join(PerfilCategoria, PerfilCategoria.perfil_id == PerfilProfesional.id)
            .filter(
                PerfilCategoria.categoria_id == categoria_id,
                PerfilProfesional.estado == "ACTIVO",
                PerfilProfesional.embedding.is_(None),
                PerfilProfesional.descripcion.isnot(None),
            )
            .all()
        )
        if perfiles_sin_embedding:
            from app.services.embedding_service import EmbeddingService
            for perfil_pendiente in perfiles_sin_embedding:
                descripcion = (perfil_pendiente.descripcion or "").strip()
                if len(descripcion) >= 10:
                    perfil_pendiente.embedding = EmbeddingService.generar_embedding(descripcion)
            db.session.flush()

        if embedding is None or len(embedding) != 384:
            raise ValueError("El embedding de la solicitud no es válido (se esperan 384 dimensiones).")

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

        # 👇 2. Excluir al propio usuario si se indica su ID
        if excluir_usuario_id is not None:
            query = query.filter(Usuario.id != excluir_usuario_id)
        
        # La certificación solo es obligatoria cuando el servicio la exige.
        if servicio and servicio.requiere_certificacion:
            query = query.filter(certificacion_valida)

        # Si el prestador declaró servicios específicos, priorizamos/filtramos
        # por ese servicio; perfiles antiguos sin detalle conservan compatibilidad.
        if servicio_id:
            tiene_servicios_declarados = exists(select(PerfilServicio.id).where(
                PerfilServicio.perfil_id == PerfilProfesional.id
            ))
            declara_servicio = exists(select(PerfilServicio.id).where(
                PerfilServicio.perfil_id == PerfilProfesional.id,
                PerfilServicio.servicio_id == servicio_id
            ))
            query = query.filter(or_(~tiene_servicios_declarados, declara_servicio))

        filas = query.order_by(distancia_vector.asc()).limit(500).all()
        candidatos = []
        ciudad_norm = cls._texto_normalizado(ciudad)
        provincia_norm = cls._texto_normalizado(provincia or ciudad)
        departamento_norm = cls._texto_normalizado(departamento)
        distrito_norm = cls._texto_normalizado(distrito)

        for perfil, usuario, ubicacion, distancia_vector_value in filas:
            similitud = cls._normalizar(1.0 - float(distancia_vector_value))
            rating = float(perfil.puntuacion or 0)
            reputacion = cls._normalizar(rating / 5.0) if rating > 0 else 0.5
            distancia = None

            tiene_geo_prestador = (ubicacion is not None and ubicacion.latitud is not None and ubicacion.longitud is not None)
            if latitud is not None and tiene_geo_prestador:
                distancia = cls.distancia_km(latitud, longitud, ubicacion.latitud, ubicacion.longitud)
                # El radio tiene un valor operativo por defecto para registros antiguos.
                radio = float(ubicacion.radio_atencion_km or 10)
                if distancia > radio:
                    continue
                proximidad = cls._normalizar(1 - distancia / radio)
            else:
                # Fallback geográfico: ciudad/distrito cuando uno de los dos no tiene coordenadas.
                ciudad_prestador = cls._texto_normalizado(perfil.ciudad)
                provincia_prestador = cls._texto_normalizado(
                    ubicacion.provincia if ubicacion else None
                )
                # Compatibilidad con datos históricos: ciudad del perfil puede
                # contener la provincia o el nombre de la ciudad de referencia.
                if ciudad_norm and ciudad_prestador != ciudad_norm and not (
                    provincia_norm and provincia_prestador == provincia_norm
                ) and not (provincia_norm and ciudad_prestador == provincia_norm):
                    continue
                departamento_prestador = cls._texto_normalizado(
                    ubicacion.departamento if ubicacion else None
                )
                if departamento_norm and departamento_prestador and departamento_prestador != departamento_norm:
                    continue
                distrito_prestador = cls._texto_normalizado(
                    (ubicacion.distrito if ubicacion else None) or perfil.distrito
                )
                # Sin coordenadas no descartamos por una variación del distrito:
                # damos mejor proximidad cuando coincide y menor cuando no coincide.
                proximidad = 0.60 if (
                    not distrito_norm or not distrito_prestador or distrito_norm == distrito_prestador
                ) else 0.35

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
            embedding=demanda.embedding, categoria_id=demanda.categoria_id, excluir_usuario_id=demanda.cliente_id,
            ciudad=demanda.ciudad, distrito=demanda.distrito,
            latitud=demanda.latitud, longitud=demanda.longitud,
            servicio_id=demanda.servicio_id, limite=limite,
            departamento=getattr(demanda, "departamento", None),
            provincia=getattr(demanda, "provincia", None),
        )
        ids_candidatos = {item["perfil_id"] for item in candidatos}
        # Una nueva búsqueda expira coincidencias pendientes que ya no cumplen
        # las condiciones actuales (perfil suspendido, radio, categoría, etc.).
        anteriores = Matching.query.filter(
            Matching.demanda_id == demanda.id,
            Matching.estado.in_(["PENDIENTE", "NOTIFICADO"]),
        ).all()
        for anterior in anteriores:
            if anterior.perfil_id not in ids_candidatos:
                anterior.estado = "EXPIRADO"

        for item in candidatos:
            match = Matching.query.filter_by(
                demanda_id=demanda.id, perfil_id=item["perfil_id"]
            ).first()
            if match is None:
                match = Matching(
                    demanda_id=demanda.id, perfil_id=item["perfil_id"],
                    estado="PENDIENTE"
                )
                db.session.add(match)
            # No se altera una decisión explícita del cliente/prestador.
            if match.estado in (None, "PENDIENTE", "NOTIFICADO", "EXPIRADO"):
                match.estado = "PENDIENTE"
                match.similitud = Decimal(str(item["similitud"]))
                match.reputacion = Decimal(str(item["reputacion"]))
                match.proximidad = Decimal(str(item["proximidad"]))
                match.distancia_km = (
                    Decimal(str(item["distancia_km"]))
                    if item["distancia_km"] is not None else None
                )
                match.score = Decimal(str(item["score"]))
        return candidatos
