from sqlalchemy import or_
from sqlalchemy.orm import joinedload
from app.extensions.database import db
from app.models import Usuario, PerfilProfesional, Categoria, Servicio, PerfilServicio, PerfilCategoria, Certificacion, Rol, Ubicacion
from app.services.auditoria_service import AuditoriaService


class PrestadorService:
    @staticmethod
    def listar(filtro=None, estado=None):
        query = (
            PerfilProfesional.query
            .join(Usuario, Usuario.id == PerfilProfesional.usuario_id)
            .options(
                joinedload(PerfilProfesional.usuario),
                joinedload(PerfilProfesional.categorias),
                joinedload(PerfilProfesional.certificaciones),
            )
            .filter(or_(Usuario.rol == "PRESTADOR", Usuario.roles_rel.any(Rol.codigo == "PRESTADOR")))
        )
        if filtro:
            term = f"%{filtro.strip()}%"
            query = query.filter(or_(
                Usuario.nombres.ilike(term),
                Usuario.apellidos.ilike(term),
                Usuario.email.ilike(term),
                PerfilProfesional.ciudad.ilike(term),
                PerfilProfesional.distrito.ilike(term),
            ))
        if estado in {"PENDIENTE", "ACTIVO", "SUSPENDIDO", "RECHAZADO"}:
            query = query.filter(PerfilProfesional.estado == estado)
        return query.order_by(PerfilProfesional.created_at.desc()).all()

    @staticmethod
    def obtener(perfil_id):
        perfil = db.session.get(PerfilProfesional, perfil_id)
        if not perfil:
            raise ValueError("No se encontró el perfil profesional.")
        return perfil

    @staticmethod
    def actualizar(perfil_id, datos):
        """Actualiza perfil y relaciones de categorías/servicios en una sola transacción."""
        perfil = PrestadorService.obtener(perfil_id)
        try:
            descripcion = str(datos.get("descripcion", perfil.descripcion) or "").strip()
            ciudad = str(datos.get("ciudad", perfil.ciudad) or "").strip()
            distrito = str(datos.get("distrito", perfil.distrito or "") or "").strip()
            departamento = str(datos.get("departamento") or "Ayacucho").strip()
            provincia = str(datos.get("provincia") or "").strip()

            try:
                experiencia = int(datos.get("experiencia_anios", perfil.experiencia_anios))
            except (TypeError, ValueError):
                raise ValueError("Los años de experiencia deben ser un número entero.")

            if not 0 <= experiencia <= 60:
                raise ValueError("Los años de experiencia deben estar entre 0 y 60.")
            if len(descripcion) < 20:
                raise ValueError("La descripción profesional debe tener al menos 20 caracteres.")
            if not ciudad:
                raise ValueError("La ciudad es obligatoria.")
            if not departamento or not provincia or not distrito:
                raise ValueError("Departamento, provincia y distrito son obligatorios.")

            # servicio_ids representa el conjunto completo deseado (no una sola
            # transacción). Solo se modifican las filas que realmente cambiaron.
            raw_servicios = datos.get("servicio_ids", [])
            if not isinstance(raw_servicios, list):
                raise ValueError("Los servicios deben enviarse como una lista.")

            try:
                servicio_ids = sorted({int(v) for v in raw_servicios if str(v).strip()})
            except (TypeError, ValueError):
                raise ValueError("Hay identificadores de servicios no válidos.")

            if not servicio_ids:
                raise ValueError("Selecciona al menos un servicio que puedas realizar.")

            servicios = Servicio.query.filter(
                Servicio.id.in_(servicio_ids),
                Servicio.activo.is_(True)
            ).all()
            if {int(s.id) for s in servicios} != set(servicio_ids):
                raise ValueError("Uno o más servicios seleccionados ya no están activos.")

            # Las categorías se derivan del catálogo de servicios. Así se evita
            # mantener categorías generales que el prestador no ofrece realmente.
            categoria_ids = sorted({int(s.categoria_id) for s in servicios})
            categorias = Categoria.query.filter(
                Categoria.id.in_(categoria_ids),
                Categoria.activo.is_(True)
            ).all()
            if {int(c.id) for c in categorias} != set(categoria_ids):
                raise ValueError("Una o más categorías de los servicios no están activas.")

            # Datos del perfil
            perfil.descripcion = descripcion
            from app.services.embedding_service import EmbeddingService
            perfil.embedding = EmbeddingService.generar_embedding(descripcion)
            perfil.experiencia_anios = experiencia
            perfil.ciudad = ciudad
            perfil.distrito = distrito

            # Sincronización por diferencias: conserva todos los servicios que
            # siguen seleccionados y agrega/elimina únicamente los necesarios.
            relaciones_actuales = PerfilServicio.query.filter_by(
                perfil_id=perfil.id
            ).all()
            actuales_por_id = {int(r.servicio_id): r for r in relaciones_actuales}
            ids_actuales = set(actuales_por_id)
            ids_nuevos = set(servicio_ids)

            for servicio_id in ids_actuales - ids_nuevos:
                db.session.delete(actuales_por_id[servicio_id])
            for servicio_id in ids_nuevos - ids_actuales:
                db.session.add(PerfilServicio(
                    perfil_id=perfil.id,
                    servicio_id=servicio_id
                ))

            categorias_actuales = PerfilCategoria.query.filter_by(
                perfil_id=perfil.id
            ).all()
            categorias_por_id = {int(r.categoria_id): r for r in categorias_actuales}
            ids_cat_actuales = set(categorias_por_id)
            ids_cat_nuevos = set(categoria_ids)

            for categoria_id in ids_cat_actuales - ids_cat_nuevos:
                db.session.delete(categorias_por_id[categoria_id])
            for categoria_id in ids_cat_nuevos - ids_cat_actuales:
                db.session.add(PerfilCategoria(
                    perfil_id=perfil.id,
                    categoria_id=categoria_id
                ))
            db.session.flush()

            ubicacion = Ubicacion.query.filter_by(perfil_id=perfil.id).with_for_update().first()
            if ubicacion is None:
                ubicacion = Ubicacion(perfil_id=perfil.id)
                db.session.add(ubicacion)
            ubicacion.departamento = departamento
            ubicacion.provincia = provincia
            ubicacion.distrito = distrito

            db.session.commit()
            db.session.expire(perfil, ["categorias", "servicios_asociados", "ubicacion"])
            return perfil
        except ValueError:
            db.session.rollback()
            raise
        except Exception:
            db.session.rollback()
            raise

    @staticmethod
    def tiene_certificacion_vigente(perfil):
        from datetime import date
        hoy = date.today()
        return any(
            cert.estado == "APROBADA"
            and (cert.fecha_vencimiento is None or cert.fecha_vencimiento >= hoy)
            for cert in perfil.certificaciones
        )

    @staticmethod
    def cambiar_estado(
        perfil_id, estado, actor_id=None, ip=None, user_agent=None
    ):
        permitidos = {"PENDIENTE", "ACTIVO", "SUSPENDIDO", "RECHAZADO"}
        if estado not in permitidos:
            raise ValueError("Estado no permitido.")

        perfil = PrestadorService.obtener(perfil_id)
        anterior = perfil.estado

        perfil.estado = estado
        AuditoriaService.registrar(
            actor_id=actor_id,
            accion="PRESTADOR_ESTADO_CAMBIADO",
            entidad="PerfilProfesional",
            entidad_id=perfil.id,
            detalles={
                "estado_anterior": anterior,
                "estado_nuevo": estado,
                "usuario_id": perfil.usuario_id,
            },
            ip=ip,
            user_agent=user_agent,
        )
        db.session.commit()
        return perfil
