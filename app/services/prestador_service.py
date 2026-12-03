from sqlalchemy import or_
from sqlalchemy.orm import joinedload
from app.extensions.database import db
from app.models import Usuario, PerfilProfesional, Categoria, Servicio, PerfilServicio, Certificacion, Rol, Ubicacion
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
        perfil = PrestadorService.obtener(perfil_id)
        descripcion = datos.get("descripcion", perfil.descripcion)
        ciudad = datos.get("ciudad", perfil.ciudad)
        distrito = datos.get("distrito", perfil.distrito or "")
        try:
            experiencia = int(datos.get("experiencia_anios", perfil.experiencia_anios))
        except (TypeError, ValueError):
            raise ValueError("Los años de experiencia deben ser un número entero.")
        if experiencia < 0 or experiencia > 60:
            raise ValueError("Los años de experiencia deben estar entre 0 y 60.")
        if not str(ciudad).strip():
            raise ValueError("La ciudad es obligatoria.")
        if len(str(descripcion or "").strip()) < 20:
            raise ValueError("La descripción profesional debe tener al menos 20 caracteres.")

        servicio_ids = datos.get("servicio_ids", [])
        if not isinstance(servicio_ids, list):
            raise ValueError("La lista de servicios seleccionados no es válida.")
        try:
            ids_servicios = list(dict.fromkeys(int(value) for value in servicio_ids))
        except (TypeError, ValueError):
            raise ValueError("Uno de los servicios seleccionados no es válido.")
        if not ids_servicios:
            raise ValueError("Selecciona al menos un servicio que puedas realizar.")
        servicios = Servicio.query.filter(
            Servicio.id.in_(ids_servicios), Servicio.activo.is_(True)
        ).all()
        if len(servicios) != len(ids_servicios):
            raise ValueError("Selecciona únicamente servicios activos.")

        categoria_ids = datos.get("categoria_ids", [])
        if not isinstance(categoria_ids, list):
            raise ValueError("La lista de especialidades no es válida.")
        if ids_servicios:
            categorias = list({s.categoria_id: s.categoria for s in servicios}.values())
        elif categoria_ids:
            try:
                ids = [int(value) for value in categoria_ids]
            except (TypeError, ValueError):
                raise ValueError("Una de las categorías seleccionadas no es válida.")
            categorias = Categoria.query.filter(
                Categoria.id.in_(ids), Categoria.activo.is_(True)
            ).all()
            if len(categorias) != len(set(ids)):
                raise ValueError("Selecciona únicamente categorías activas.")
        else:
            categorias = []

        departamento = str(datos.get("departamento") or "Ayacucho").strip()
        provincia = str(datos.get("provincia") or "").strip()
        if not departamento or not provincia:
            raise ValueError("Departamento y provincia son obligatorios.")

        perfil.descripcion = str(descripcion or "").strip()
        if perfil.descripcion:
            from app.services.embedding_service import EmbeddingService
            perfil.embedding = EmbeddingService.generar_embedding(perfil.descripcion)
        perfil.experiencia_anios = experiencia
        perfil.ciudad = str(ciudad).strip()
        perfil.distrito = str(distrito or "").strip() or None
        perfil.categorias = categorias

        # Guardar servicios específicos sin perder la relación histórica por categoría.
        PerfilServicio.query.filter_by(perfil_id=perfil.id).delete(synchronize_session=False)
        for servicio in servicios:
            db.session.add(PerfilServicio(perfil_id=perfil.id, servicio_id=servicio.id))

        ubicacion = Ubicacion.query.filter_by(perfil_id=perfil.id).first()
        if ubicacion is None:
            ubicacion = Ubicacion(
                perfil_id=perfil.id, departamento=departamento,
                provincia=provincia, distrito=str(distrito or "").strip() or "No especificado"
            )
            db.session.add(ubicacion)
        else:
            ubicacion.departamento = departamento
            ubicacion.provincia = provincia
            ubicacion.distrito = str(distrito or "").strip() or ubicacion.distrito
        db.session.commit()
        return perfil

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
