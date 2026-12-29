from decimal import Decimal, InvalidOperation

from app.extensions.database import db
from app.models import Categoria, Demanda, Servicio, Usuario, Matching, PerfilProfesional, EventoDemanda
from app.services.embedding_service import EmbeddingService
from app.services.matching_service import MatchingService


class DemandaService:
    """Crea la demanda y genera sus coincidencias en una sola transacción."""

    @staticmethod
    def _decimal_coordenada(valor, nombre, minimo, maximo):
        if valor in (None, ""):
            return None
        try:
            numero = Decimal(str(valor))
        except (InvalidOperation, TypeError, ValueError):
            raise ValueError("{} no es una coordenada válida.".format(nombre))
        if not numero.is_finite() or numero < Decimal(str(minimo)) or numero > Decimal(str(maximo)):
            raise ValueError("{} está fuera del rango permitido.".format(nombre))
        return numero

    @classmethod
    def crear_demanda(cls, datos, cliente_id=None):
        try:
            cliente_id = cliente_id or datos.get("cliente_id")
            if not cliente_id:
                raise ValueError("No se pudo identificar al cliente que registra la solicitud.")
            cliente = db.session.get(Usuario, cliente_id)
            if not cliente or not cliente.activo or not cliente.has_role("CLIENTE"):
                raise ValueError("El cliente no existe, no está habilitado o no tiene el rol CLIENTE.")

            requeridos = ("categoria_id", "titulo", "descripcion", "ciudad", "distrito")
            for campo in requeridos:
                if not str(datos.get(campo) or "").strip():
                    raise ValueError("El campo {} es obligatorio.".format(campo))

            try:
                categoria_id = int(datos["categoria_id"])
            except (TypeError, ValueError):
                raise ValueError("Selecciona una categoría válida.")
            categoria = db.session.get(Categoria, categoria_id)
            if not categoria or not categoria.activo:
                raise ValueError("La categoría seleccionada no existe o está inactiva.")

            servicio_id = datos.get("servicio_id") or None
            if servicio_id:
                servicio = db.session.get(Servicio, int(servicio_id))
                if not servicio or not servicio.activo or servicio.categoria_id != categoria_id:
                    raise ValueError("El servicio seleccionado no corresponde a la categoría.")
                servicio_id = servicio.id

            latitud = cls._decimal_coordenada(datos.get("latitud"), "La latitud", -90, 90)
            longitud = cls._decimal_coordenada(datos.get("longitud"), "La longitud", -180, 180)
            if (latitud is None) != (longitud is None):
                raise ValueError("Debes registrar latitud y longitud juntas.")

            titulo = str(datos["titulo"]).strip()
            descripcion = str(datos["descripcion"]).strip()
            embedding = EmbeddingService.generar_embedding("{}. {}".format(titulo, descripcion))
            demanda = Demanda(
                cliente_id=cliente.id, categoria_id=categoria_id, servicio_id=servicio_id,
                titulo=titulo, descripcion=descripcion,
                departamento=(str(datos.get("departamento") or "Ayacucho").strip() or "Ayacucho"),
                provincia=(str(datos.get("provincia") or datos["ciudad"]).strip()),
                ciudad=str(datos["ciudad"]).strip(),
                distrito=str(datos["distrito"]).strip(), direccion=(datos.get("direccion") or "").strip() or None,
                referencia=(datos.get("referencia") or "").strip() or None,
                latitud=latitud, longitud=longitud, embedding=embedding, estado="EN_MATCHING",
            )
            db.session.add(demanda)
            db.session.flush()

            # Un único motor de matching evita que la ruta y el servicio tengan reglas diferentes.
            prestadores = MatchingService.generar_matches(demanda, limite=10)
            prestador_seleccionado = datos.get("prestador_id")
            if prestador_seleccionado not in (None, ""):
                try:
                    prestador_seleccionado = int(prestador_seleccionado)
                except (TypeError, ValueError):
                    raise ValueError("El prestador seleccionado no es válido.")
                perfil_directo = db.session.get(PerfilProfesional, prestador_seleccionado)
                if (not perfil_directo or perfil_directo.estado != "ACTIVO" or
                        not any(c.id == categoria_id and c.activo for c in perfil_directo.categorias)):
                    raise ValueError("El prestador elegido ya no está disponible para esa categoría.")
                match_directo = Matching.query.filter_by(demanda_id=demanda.id, perfil_id=perfil_directo.id).first()
                if match_directo is None:
                    match_directo = Matching(demanda_id=demanda.id, perfil_id=perfil_directo.id,
                                             similitud=1, reputacion=1, proximidad=1, score=1, estado="PENDIENTE")
                    db.session.add(match_directo)
                elif match_directo.estado in ("RECHAZADO", "EXPIRADO"):
                    match_directo.estado = "PENDIENTE"
                    match_directo.score = 1
                if not any(c.get("perfil_id") == perfil_directo.id for c in prestadores):
                    prestadores.insert(0, {"perfil_id": perfil_directo.id, "usuario_id": perfil_directo.usuario_id,
                                           "nombre": perfil_directo.usuario.nombre_completo,
                                           "descripcion": perfil_directo.descripcion or "",
                                           "ciudad": perfil_directo.ciudad, "distrito": perfil_directo.distrito,
                                           "puntuacion": float(perfil_directo.puntuacion or 0),
                                           "trabajos_completados": perfil_directo.trabajos_completados or 0,
                                           "score": 1.0, "distancia_km": None})
            # Aviso prioritario para cada prestador que recibe una oportunidad nueva.
            for candidato in prestadores:
                match = Matching.query.filter_by(demanda_id=demanda.id, perfil_id=candidato["perfil_id"]).first()
                perfil = db.session.get(PerfilProfesional, candidato["perfil_id"])
                if match and perfil and not EventoDemanda.query.filter_by(
                    matching_id=match.id, destinatario_id=perfil.usuario_id,
                    tipo="OPORTUNIDAD_NUEVA", leido=False
                ).first():
                    db.session.add(EventoDemanda(
                        demanda_id=demanda.id, matching_id=match.id,
                        remitente_id=cliente.id, destinatario_id=perfil.usuario_id,
                        tipo="OPORTUNIDAD_NUEVA",
                        mensaje="Tienes una nueva oportunidad de trabajo: {}".format(demanda.titulo)
                    ))
            demanda.estado = "PUBLICADA"
            db.session.commit()
            return {"success": True, "demanda_id": demanda.id, "estado": demanda.estado,
                    "total_prestadores": len(prestadores), "prestadores": prestadores}
        except Exception:
            db.session.rollback()
            raise

    @classmethod
    def volver_a_buscar_matches(cls, demanda_id, cliente_id=None, limite=10):
        """Reejecuta matching a petición del cliente sin duplicar coincidencias."""
        try:
            
            demanda = db.session.get(Demanda, demanda_id)
            if not demanda:
                raise ValueError("No se encontró la solicitud.")
            if cliente_id is not None and demanda.cliente_id != cliente_id:
                raise PermissionError("No tienes permiso para actualizar esta solicitud.")
            if demanda.estado in {"CANCELADA", "COMPLETADA", "ASIGNADA", "EN_PROCESO"}:
                raise ValueError("No se pueden buscar prestadores para una solicitud cerrada o ya asignada.")
 
            if demanda.embedding is None or len(demanda.embedding) == 0:
                demanda.embedding = EmbeddingService.generar_embedding(
                    "{}. {}".format(demanda.titulo, demanda.descripcion)
                )

            candidatos = MatchingService.generar_matches(demanda, limite=limite)
            for candidato in candidatos:
                match = Matching.query.filter_by(demanda_id=demanda.id, perfil_id=candidato["perfil_id"]).first()
                perfil = db.session.get(PerfilProfesional, candidato["perfil_id"])
                aviso_pendiente = EventoDemanda.query.filter_by(
                    matching_id=match.id, destinatario_id=perfil.usuario_id,
                    tipo="OPORTUNIDAD_NUEVA", leido=False
                ).first() if match and perfil else None
                if match and perfil and not aviso_pendiente:
                    db.session.add(EventoDemanda(
                        demanda_id=demanda.id, matching_id=match.id,
                        remitente_id=demanda.cliente_id, destinatario_id=perfil.usuario_id,
                        tipo="OPORTUNIDAD_NUEVA",
                        mensaje="Hay una nueva oportunidad compatible: {}".format(demanda.titulo)
                    ))
            demanda.estado = "PUBLICADA"
            db.session.commit()
            return {"demanda_id": demanda.id, "total_prestadores": len(candidatos),
                    "prestadores": candidatos}
        except Exception:
            db.session.rollback()
            raise

    @classmethod
    def actualizar_demanda_publicada(cls, demanda_id, cliente_id, datos):
        """Edita una solicitud únicamente mientras siga publicada y sin confirmar."""
        try:
            demanda = Demanda.query.filter_by(
                id=demanda_id, cliente_id=cliente_id
            ).with_for_update().first()
            if not demanda:
                raise ValueError("No se encontró la solicitud o no tienes permiso.")
            if demanda.estado != "PUBLICADA":
                raise ValueError("Solo puedes editar solicitudes que continúen publicadas y sin confirmar.")
            titulo = str(datos.get("titulo") or "").strip()
            descripcion = str(datos.get("descripcion") or "").strip()
            if len(titulo) < 5 or len(titulo) > 200:
                raise ValueError("El título debe tener entre 5 y 200 caracteres.")
            if len(descripcion) < 10:
                raise ValueError("La descripción debe tener al menos 10 caracteres.")
            demanda.titulo = titulo
            demanda.descripcion = descripcion
            demanda.embedding = EmbeddingService.generar_embedding("{}. {}".format(titulo, descripcion))
            candidatos = MatchingService.generar_matches(demanda, limite=10)
            for candidato in candidatos:
                match = Matching.query.filter_by(
                    demanda_id=demanda.id, perfil_id=candidato["perfil_id"]
                ).first()
                perfil = db.session.get(PerfilProfesional, candidato["perfil_id"])
                if match and perfil and match.estado in ("PENDIENTE", "NOTIFICADO"):
                    db.session.add(EventoDemanda(
                        demanda_id=demanda.id, matching_id=match.id,
                        remitente_id=cliente_id, destinatario_id=perfil.usuario_id,
                        tipo="OPORTUNIDAD_ACTUALIZADA",
                        mensaje="Se actualizó una solicitud compatible: {}".format(titulo)
                    ))
            db.session.commit()
            return {"demanda_id": demanda.id, "total_prestadores": len(candidatos)}
        except Exception:
            db.session.rollback()
            raise
