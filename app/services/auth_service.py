from app.extensions.database import db
from app.models import Categoria, IdentidadOAuth, PerfilProfesional, PerfilServicio, Servicio, Ubicacion, Usuario


class AuthService:
    ROLES_PUBLICOS = {"CLIENTE", "PRESTADOR"}

    @staticmethod
    def autenticar(email, password):
        email = (email or "").strip().lower()
        password = password or ""
        if not email or not password:
            return None
        usuario = Usuario.query.filter_by(email=email).first()
        if not usuario or not usuario.activo or not usuario.check_password(password):
            return None
        return usuario

    @staticmethod
    def _validar_datos_prestador(datos):
        try:
            experiencia = int(datos.get("experiencia_anios") or 0)
        except (TypeError, ValueError):
            raise ValueError("Los años de experiencia deben ser un número entero.")
        if experiencia < 0 or experiencia > 60:
            raise ValueError("Los años de experiencia deben estar entre 0 y 60.")
        ciudad = (datos.get("ciudad") or "Ayacucho").strip()
        if not ciudad:
            raise ValueError("La ciudad del prestador es obligatoria.")
        return experiencia, ciudad

    @staticmethod
    def _categorias_activas(categoria_ids):
        if not categoria_ids:
            return []
        try:
            ids = list({int(value) for value in categoria_ids})
        except (TypeError, ValueError):
            raise ValueError("Una de las categorías seleccionadas no es válida.")
        categorias = Categoria.query.filter(
            Categoria.id.in_(ids), Categoria.activo.is_(True)
        ).all()
        if len(categorias) != len(ids):
            raise ValueError("Selecciona únicamente categorías activas.")
        return categorias

    @classmethod
    def _crear_perfil_prestador(cls, usuario, datos=None):
        datos = datos or {}
        experiencia, ciudad = cls._validar_datos_prestador(datos)
        categorias = cls._categorias_activas(datos.get("categoria_ids") or [])
        perfil = usuario.perfil_profesional
        if perfil is None:
            descripcion = (
                datos.get("descripcion")
                or "Perfil profesional pendiente de completar."
            ).strip()
            embedding = None
            if len(descripcion) >= 10 and not descripcion.lower().startswith("perfil profesional pendiente"):
                from app.services.embedding_service import EmbeddingService
                embedding = EmbeddingService.generar_embedding(descripcion)
            perfil = PerfilProfesional(
                usuario_id=usuario.id,
                descripcion=descripcion,
                embedding=embedding,
                experiencia_anios=experiencia,
                ciudad=ciudad,
                distrito=(datos.get("distrito") or "").strip() or None,
                estado="PENDIENTE",
                certificado=False,
            )
            db.session.add(perfil)
            db.session.flush()
        if categorias:
            perfil.categorias = categorias
        servicio_ids = datos.get("servicio_ids") or []
        if servicio_ids:
            try:
                ids_servicios = list({int(value) for value in servicio_ids})
            except (TypeError, ValueError):
                raise ValueError("Uno de los servicios seleccionados no es válido.")
            servicios = Servicio.query.filter(
                Servicio.id.in_(ids_servicios), Servicio.activo.is_(True)
            ).all()
            if len(servicios) != len(ids_servicios):
                raise ValueError("Selecciona únicamente servicios activos.")
            categorias_ids = {categoria.id for categoria in categorias}
            if any(servicio.categoria_id not in categorias_ids for servicio in servicios):
                raise ValueError("Cada servicio debe pertenecer a una especialidad seleccionada.")
            existentes = {rel.servicio_id for rel in perfil.servicios_asociados}
            for servicio in servicios:
                if servicio.id not in existentes:
                    db.session.add(PerfilServicio(perfil_id=perfil.id, servicio_id=servicio.id))
        cls._guardar_ubicacion_inicial(perfil, datos)
        return perfil

    @staticmethod
    def _guardar_ubicacion_inicial(perfil, datos):
        """Guarda ubicación y radio inicial cuando se proporcionan en el registro."""
        departamento = (datos.get("departamento") or "Ayacucho").strip()
        provincia = (datos.get("provincia") or datos.get("ciudad") or "").strip()
        distrito = (datos.get("distrito") or "").strip()
        if not provincia or not distrito:
            return None

        def decimal_opcional(valor, nombre, minimo, maximo):
            from decimal import Decimal, InvalidOperation
            if valor in (None, ""):
                return None
            try:
                numero = Decimal(str(valor))
            except (InvalidOperation, TypeError, ValueError):
                raise ValueError("{} no es válido.".format(nombre))
            if not numero.is_finite() or numero < Decimal(str(minimo)) or numero > Decimal(str(maximo)):
                raise ValueError("{} está fuera del rango permitido.".format(nombre))
            return numero

        latitud = decimal_opcional(datos.get("latitud"), "La latitud", -90, 90)
        longitud = decimal_opcional(datos.get("longitud"), "La longitud", -180, 180)
        if (latitud is None) != (longitud is None):
            raise ValueError("Debes proporcionar latitud y longitud juntas.")
        radio = decimal_opcional(datos.get("radio_atencion_km") or 10, "El radio de atención", 0.5, 500)
        ubicacion = Ubicacion.query.filter_by(perfil_id=perfil.id).first()
        if ubicacion is None:
            ubicacion = Ubicacion(perfil_id=perfil.id)
            db.session.add(ubicacion)
        ubicacion.departamento = departamento or "Ayacucho"
        ubicacion.provincia = provincia
        ubicacion.distrito = distrito
        ubicacion.direccion = (datos.get("direccion") or "").strip() or None
        ubicacion.referencia = (datos.get("referencia") or "").strip() or None
        ubicacion.latitud = latitud
        ubicacion.longitud = longitud
        ubicacion.radio_atencion_km = radio
        ubicacion.activo = True
        return ubicacion

    @classmethod
    def registrar(cls, datos):
        nombres = (datos.get("nombres") or "").strip()
        apellidos = (datos.get("apellidos") or "").strip()
        email = (datos.get("email") or "").strip().lower()
        password = datos.get("password") or ""
        rol = (datos.get("rol") or "CLIENTE").upper()

        if not nombres or not apellidos:
            raise ValueError("Ingresa nombres y apellidos.")
        if not email or "@" not in email:
            raise ValueError("Ingresa un correo electrónico válido.")
        if rol not in cls.ROLES_PUBLICOS:
            raise ValueError("Rol de registro no permitido.")
        if len(password) < 10:
            raise ValueError("La contraseña debe tener al menos 10 caracteres.")
        if Usuario.query.filter_by(email=email).first():
            raise ValueError("Ya existe una cuenta con ese correo. Inicia sesión y agrega el otro modo desde tu cuenta.")
        if rol == "PRESTADOR":
            descripcion = (datos.get("descripcion") or "").strip()
            if len(descripcion) < 10:
                raise ValueError("Describe tu experiencia y los servicios que ofreces (mínimo 10 caracteres).")
            if not datos.get("categoria_ids"):
                raise ValueError("Selecciona al menos una especialidad para tu perfil de prestador.")

        try:
            usuario = Usuario(
                nombres=nombres,
                apellidos=apellidos,
                email=email,
                telefono=(datos.get("telefono") or "").strip() or None,
                rol=rol,
                activo=True,
            )
            usuario.set_password(password)
            db.session.add(usuario)
            db.session.flush()
            usuario.add_role(rol)

            if rol == "PRESTADOR":
                cls._crear_perfil_prestador(usuario, datos)

            db.session.commit()
            return usuario
        except Exception:
            db.session.rollback()
            raise

    @classmethod
    def agregar_rol(cls, usuario, rol, datos=None):
        rol = (rol or "").upper()
        datos = datos or {}
        if rol not in cls.ROLES_PUBLICOS:
            raise ValueError("Solo puedes agregar los roles CLIENTE o PRESTADOR.")
        if rol == "PRESTADOR" and not usuario.has_role("PRESTADOR"):
            if len((datos.get("descripcion") or "").strip()) < 10:
                raise ValueError("Describe tu experiencia y los servicios que ofreces (mínimo 10 caracteres).")
            if not datos.get("categoria_ids"):
                raise ValueError("Selecciona al menos una especialidad para tu perfil de prestador.")
        try:
            if usuario.has_role(rol):
                if rol == "PRESTADOR" and usuario.perfil_profesional is None:
                    cls._crear_perfil_prestador(usuario, datos)
                    db.session.commit()
                    return usuario
                raise ValueError("Tu cuenta ya tiene ese rol habilitado.")

            usuario.add_role(rol)
            if rol == "PRESTADOR":
                cls._crear_perfil_prestador(usuario, datos)
            db.session.commit()
            return usuario
        except Exception:
            db.session.rollback()
            raise

    @classmethod
    def registrar_google(cls, userinfo, rol="CLIENTE"):
        email = (userinfo.get("email") or "").strip().lower()
        subject = userinfo.get("sub")
        if not email or not subject or userinfo.get("email_verified") is not True:
            raise ValueError("Google no devolvió un correo verificado.")
        rol = (rol or "CLIENTE").upper()
        if rol not in cls.ROLES_PUBLICOS:
            rol = "CLIENTE"
        if Usuario.query.filter_by(email=email).first():
            raise ValueError(
                "Ya existe una cuenta con este correo. Inicia sesión con tu método actual y agrega Google desde tu cuenta."
            )

        nombre = (userinfo.get("given_name") or userinfo.get("name") or "Usuario").strip()
        apellido = (userinfo.get("family_name") or "").strip()
        if not apellido:
            partes = nombre.split()
            if len(partes) > 1:
                nombre, apellido = partes[0], " ".join(partes[1:])
            else:
                apellido = "Google"

        try:
            usuario = Usuario(
                nombres=nombre[:100],
                apellidos=apellido[:100],
                email=email,
                telefono=None,
                password_hash=None,
                rol=rol,
                activo=True,
            )
            db.session.add(usuario)
            db.session.flush()
            usuario.add_role(rol)
            db.session.add(IdentidadOAuth(
                usuario_id=usuario.id,
                proveedor="google",
                proveedor_usuario_id=str(subject),
                email_proveedor=email,
            ))
            if rol == "PRESTADOR":
                cls._crear_perfil_prestador(usuario)
            db.session.commit()
            return usuario
        except Exception:
            db.session.rollback()
            raise

    @staticmethod
    def vincular_google(usuario, userinfo):
        email = (userinfo.get("email") or "").strip().lower()
        subject = userinfo.get("sub")
        if not subject or userinfo.get("email_verified") is not True:
            raise ValueError("No se pudo verificar la identidad de Google.")
        if email != (usuario.email or "").strip().lower():
            raise ValueError("La cuenta Google debe utilizar el mismo correo de tu cuenta del Marketplace.")

        identidad = IdentidadOAuth.query.filter_by(
            proveedor="google", proveedor_usuario_id=str(subject)
        ).first()
        if identidad:
            if identidad.usuario_id == usuario.id:
                return identidad
            raise ValueError("Esta cuenta Google ya está vinculada a otro usuario.")

        try:
            identidad = IdentidadOAuth(
                usuario_id=usuario.id,
                proveedor="google",
                proveedor_usuario_id=str(subject),
                email_proveedor=email,
            )
            db.session.add(identidad)
            db.session.commit()
            return identidad
        except Exception:
            db.session.rollback()
            raise
