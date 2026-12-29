from flask import (
    Blueprint, render_template, request, redirect, url_for, flash,
    current_app, session,
)
from flask_login import login_user, logout_user, login_required, current_user
from datetime import datetime, timedelta
import hashlib, hmac, secrets, smtplib
from email.message import EmailMessage
from sqlalchemy import func

from app.models import Categoria, IdentidadOAuth, Usuario, PerfilProfesional, PerfilServicio, Servicio
from app.extensions.database import db
from app.services.auth_service import AuthService
from app.extensions.oauth import oauth

auth_bp = Blueprint("auth", __name__)


def _home_for(user):
    if user.has_role("ADMIN"):
        return url_for("admin.dashboard")
    rol_activo = session.get("rol_activo")
    if rol_activo not in user.roles_codigos:
        rol_activo = user.rol
    if rol_activo == "PRESTADOR" and user.has_role("PRESTADOR"):
        return url_for("prestadores.mi_perfil")
    return url_for("demandas.nueva_demanda")


def _google_callback_uri():
    configured = (current_app.config.get("GOOGLE_REDIRECT_URI") or "").strip()
    if configured:
        return configured
    public_base = (current_app.config.get("PUBLIC_BASE_URL") or "").strip().rstrip("/")
    callback_path = url_for("auth.google_callback")
    if public_base:
        return public_base + callback_path
    return url_for("auth.google_callback", _external=True)


def _google_client():
    if not current_app.config.get("GOOGLE_CLIENT_ID") or not current_app.config.get("GOOGLE_CLIENT_SECRET"):
        flash("El acceso con Google todavía no está configurado.", "warning")
        return None
    google = oauth.create_client("google")
    if google is None:
        current_app.logger.error("El cliente OAuth de Google no fue registrado.")
        flash("No se pudo inicializar el acceso con Google. Revisa la configuración del servidor.", "danger")
        return None
    return google


@auth_bp.route("/login", methods=["GET", "POST"])
def login():
    if current_user.is_authenticated:
        return redirect(_home_for(current_user))
    if request.method == "POST":
        usuario = AuthService.autenticar(
            request.form.get("email", ""), request.form.get("password", "")
        )
        if not usuario:
            flash("Credenciales incorrectas o cuenta desactivada.", "danger")
        else:
            session["rol_activo"] = usuario.rol
            login_user(usuario, remember=bool(request.form.get("remember")))
            flash("Bienvenido al marketplace.", "success")
            destino = request.args.get("next", "")
            if destino.startswith("/") and not destino.startswith("//"):
                return redirect(destino)
            return redirect(_home_for(usuario))
    prestadores_destacados = (PerfilProfesional.query
        .join(Usuario, Usuario.id == PerfilProfesional.usuario_id)
        .filter(Usuario.activo.is_(True), PerfilProfesional.estado == "ACTIVO",
                PerfilProfesional.premium_hasta.isnot(None), PerfilProfesional.premium_hasta > datetime.utcnow())
        .order_by((PerfilProfesional.plan_premium == "PRO").desc(),
                  PerfilProfesional.puntuacion.desc(), PerfilProfesional.trabajos_completados.desc())
        .limit(4).all())
    servicios_destacados = (db.session.query(Servicio, func.count(PerfilServicio.id).label("total"))
        .join(PerfilServicio, PerfilServicio.servicio_id == Servicio.id)
        .join(PerfilProfesional, PerfilProfesional.id == PerfilServicio.perfil_id)
        .filter(Servicio.activo.is_(True), PerfilProfesional.estado == "ACTIVO",
                PerfilProfesional.premium_hasta.isnot(None), PerfilProfesional.premium_hasta > datetime.utcnow())
        .group_by(Servicio.id).order_by(func.count(PerfilServicio.id).desc()).limit(5).all())
    categorias_destacadas = Categoria.query.filter_by(activo=True).order_by(Categoria.nombre).all()
    return render_template("auth/login.html", prestadores_destacados=prestadores_destacados,
                           servicios_destacados=servicios_destacados, categorias_destacadas=categorias_destacadas)


@auth_bp.route("/registro", methods=["GET", "POST"])
def registro():
    categorias = Categoria.query.filter_by(activo=True).order_by(Categoria.nombre).all()
    if request.method == "POST":
        datos = {
            "nombres": request.form.get("nombres", ""),
            "apellidos": request.form.get("apellidos", ""),
            "email": request.form.get("email", ""),
            "telefono": request.form.get("telefono", ""),
            "password": request.form.get("password", ""),
            "rol": request.form.get("rol", "CLIENTE"),
            "descripcion": request.form.get("descripcion", ""),
            "experiencia_anios": request.form.get("experiencia_anios", 0),
            "ciudad": request.form.get("ciudad", "Ayacucho"),
            "departamento": request.form.get("departamento", "Ayacucho"),
            "provincia": request.form.get("provincia", ""),
            "distrito": request.form.get("distrito", ""),
            "direccion": request.form.get("direccion", ""),
            "referencia": request.form.get("referencia", ""),
            "latitud": request.form.get("latitud", ""),
            "longitud": request.form.get("longitud", ""),
            "radio_atencion_km": request.form.get("radio_atencion_km", "10"),
        }
        email_verificado = session.get("registro_email_verificado")
        if not email_verificado or email_verificado != datos["email"].strip().lower():
            flash("Verifica tu correo con el código enviado antes de crear la cuenta.", "warning")
            return redirect(url_for("auth.registro", rol=datos["rol"]))
        try:
            usuario = AuthService.registrar(datos)
            session.pop("registro_email_verificado", None)
            session.pop("registro_otp", None)
            session["rol_activo"] = usuario.rol
            flash("Cuenta creada correctamente. Ya puedes iniciar sesión.", "success")
            return redirect(url_for("auth.login", next=request.args.get("next", "")))
        except ValueError as exc:
            flash(str(exc), "danger")
        except Exception:
            current_app.logger.exception("Error al registrar usuario")
            flash("No fue posible completar el registro.", "danger")
    rol_inicial = (request.args.get("rol") or "CLIENTE").upper()
    if rol_inicial not in {"CLIENTE", "PRESTADOR"}:
        rol_inicial = "CLIENTE"
    servicios = Servicio.query.filter_by(activo=True).order_by(Servicio.nombre).all()
    return render_template("auth/registro.html", categorias=categorias, servicios=servicios, rol_inicial=rol_inicial)


def _enviar_codigo_correo(destinatario, codigo):
    cfg = current_app.config
    if not all((cfg.get("MAIL_SERVER"), cfg.get("MAIL_DEFAULT_SENDER"))):
        raise RuntimeError("El servicio de correo no está configurado. Completa MAIL_SERVER y MAIL_DEFAULT_SENDER en el entorno.")
    mensaje = EmailMessage()
    mensaje["Subject"] = "Código de verificación de Chamba"
    mensaje["From"] = cfg["MAIL_DEFAULT_SENDER"]
    mensaje["To"] = destinatario
    mensaje.set_content(
        "Tu código de verificación de Chamba es: {}\n\n"
        "Vence en 10 minutos. Si no solicitaste este código, ignora este mensaje.".format(codigo)
    )
    with smtplib.SMTP(cfg["MAIL_SERVER"], cfg.get("MAIL_PORT", 587), timeout=15) as servidor:
        if cfg.get("MAIL_USE_TLS", True):
            servidor.starttls()
        if cfg.get("MAIL_USERNAME"):
            servidor.login(cfg["MAIL_USERNAME"], cfg.get("MAIL_PASSWORD", ""))
        servidor.send_message(mensaje)


@auth_bp.post("/registro/enviar-codigo")
def enviar_codigo_registro():
    payload = request.get_json(silent=True) or request.form
    email = str(payload.get("email") or "").strip().lower()
    if "@" not in email or "." not in email.rsplit("@", 1)[-1]:
        return jsonify(ok=False, message="Ingresa un correo electrónico válido."), 400
    if Usuario.query.filter_by(email=email).first():
        return jsonify(ok=False, message="Ese correo ya está registrado. Inicia sesión."), 409
    otp_anterior = session.get("registro_otp") or {}
    if otp_anterior.get("email") == email and datetime.utcnow().timestamp() - float(otp_anterior.get("enviado", 0)) < 60:
        return jsonify(ok=False, message="Espera un minuto antes de solicitar otro código."), 429
    codigo = "{:06d}".format(secrets.randbelow(1_000_000))
    try:
        _enviar_codigo_correo(email, codigo)
    except Exception as exc:
        current_app.logger.exception("No se pudo enviar el código de registro")
        return jsonify(ok=False, message=str(exc) if current_app.debug else "No fue posible enviar el código. Inténtalo más tarde."), 503
    session["registro_otp"] = {
        "email": email,
        "hash": hmac.new(str(current_app.secret_key).encode(), codigo.encode(), hashlib.sha256).hexdigest(),
        "expira": (datetime.utcnow() + timedelta(minutes=10)).timestamp(),
        "enviado": datetime.utcnow().timestamp(),
        "intentos": 0,
    }
    session.pop("registro_email_verificado", None)
    session.modified = True
    return jsonify(ok=True, message="Te enviamos un código de 6 dígitos. Revisa tu bandeja de entrada y spam.")


@auth_bp.post("/registro/verificar-codigo")
def verificar_codigo_registro():
    payload = request.get_json(silent=True) or request.form
    email = str(payload.get("email") or "").strip().lower()
    codigo = str(payload.get("codigo") or "").strip()
    otp = session.get("registro_otp") or {}
    if not otp or otp.get("email") != email:
        return jsonify(ok=False, message="Solicita un nuevo código para este correo."), 400
    if datetime.utcnow().timestamp() > float(otp.get("expira", 0)):
        session.pop("registro_otp", None)
        return jsonify(ok=False, message="El código venció. Solicita uno nuevo."), 400
    otp["intentos"] = int(otp.get("intentos", 0)) + 1
    if otp["intentos"] > 5:
        session.pop("registro_otp", None)
        return jsonify(ok=False, message="Superaste los intentos permitidos. Solicita otro código."), 429
    esperado = otp.get("hash", "")
    recibido = hmac.new(str(current_app.secret_key).encode(), codigo.encode(), hashlib.sha256).hexdigest()
    if len(codigo) != 6 or not hmac.compare_digest(esperado, recibido):
        session["registro_otp"] = otp
        return jsonify(ok=False, message="El código ingresado no es correcto."), 400
    session["registro_email_verificado"] = email
    session.pop("registro_otp", None)
    session.modified = True
    return jsonify(ok=True, message="Correo verificado correctamente. Ya puedes crear tu cuenta.")


@auth_bp.get("/google")
def google_login():
    google = _google_client()
    if google is None:
        return redirect(url_for("auth.login"))
    rol = (request.args.get("rol") or "CLIENTE").upper()
    session["google_rol"] = rol if rol in AuthService.ROLES_PUBLICOS else "CLIENTE"
    session["google_action"] = "login"
    return google.authorize_redirect(_google_callback_uri())


@auth_bp.get("/google/link")
@login_required
def google_link():
    google = _google_client()
    if google is None:
        return redirect(_home_for(current_user))
    session["google_action"] = "link"
    return google.authorize_redirect(_google_callback_uri())


@auth_bp.get("/google/callback")
def google_callback():
    google = _google_client()
    if google is None:
        return redirect(url_for("auth.login"))
    try:
        token = google.authorize_access_token()
        userinfo = token.get("userinfo")
        if not userinfo:
            response = google.get("userinfo")
            response.raise_for_status()
            userinfo = response.json()

        email = (userinfo.get("email") or "").strip().lower()
        subject = userinfo.get("sub")
        if not email or not subject or userinfo.get("email_verified") is not True:
            raise ValueError("Google no devolvió una identidad con correo verificado.")

        action = session.pop("google_action", "login")
        rol = session.pop("google_rol", "CLIENTE")
        if action == "link":
            if not current_user.is_authenticated:
                flash("Inicia sesión antes de vincular una cuenta externa.", "warning")
                return redirect(url_for("auth.login"))
            AuthService.vincular_google(current_user, userinfo)
            flash("Tu cuenta de Google quedó vinculada correctamente.", "success")
            return redirect(_home_for(current_user))

        identidad = IdentidadOAuth.query.filter_by(
            proveedor="google", proveedor_usuario_id=str(subject)
        ).first()
        if identidad:
            usuario = identidad.usuario
            if not usuario or not usuario.activo:
                flash("La cuenta está desactivada o no disponible.", "danger")
                return redirect(url_for("auth.login"))
        else:
            usuario = Usuario.query.filter_by(email=email).first()
            if usuario:
                flash(
                    "Este correo ya tiene una cuenta. Inicia sesión con tu método actual y agrega Google desde tu cuenta.",
                    "warning",
                )
                return redirect(url_for("auth.login"))
            usuario = AuthService.registrar_google(userinfo, rol=rol)

        if not usuario.activo:
            flash("Tu cuenta está desactivada. Contacta con administración.", "danger")
            return redirect(url_for("auth.login"))
        if rol in usuario.roles_codigos:
            session["rol_activo"] = rol
        elif session.get("rol_activo") not in usuario.roles_codigos:
            session["rol_activo"] = usuario.rol
        login_user(usuario)
        flash("Has iniciado sesión con Google.", "success")
        return redirect(_home_for(usuario))
    except ValueError as exc:
        current_app.logger.warning("Autenticación Google no completada: %s", exc)
        flash(str(exc), "warning")
    except Exception:
        current_app.logger.exception("Error en callback de Google")
        flash("No fue posible completar la autenticación con Google.", "danger")
    return redirect(url_for("auth.login"))


@auth_bp.route("/roles", methods=["GET", "POST"])
@login_required
def gestionar_roles():
    if request.method == "POST":
        rol = (request.form.get("rol") or "").upper()
        datos = {
            "descripcion": request.form.get("descripcion", ""),
            "experiencia_anios": request.form.get("experiencia_anios", 0),
            "ciudad": request.form.get("ciudad", "Ayacucho"),
            "departamento": request.form.get("departamento", "Ayacucho"),
            "provincia": request.form.get("provincia", ""),
            "distrito": request.form.get("distrito", ""),
            "direccion": request.form.get("direccion", ""),
            "referencia": request.form.get("referencia", ""),
            "latitud": request.form.get("latitud", ""),
            "longitud": request.form.get("longitud", ""),
            "radio_atencion_km": request.form.get("radio_atencion_km", "10"),
        }
        try:
            AuthService.agregar_rol(current_user, rol, datos)
            session["rol_activo"] = rol
            flash("El modo {} se habilitó correctamente.".format(rol.lower()), "success")
            return redirect(_home_for(current_user))
        except ValueError as exc:
            flash(str(exc), "warning")
        except Exception:
            current_app.logger.exception("No fue posible agregar el rol")
            flash("No fue posible actualizar los roles de tu cuenta.", "danger")

    categorias = Categoria.query.filter_by(activo=True).order_by(Categoria.nombre).all()
    return render_template("auth/roles.html", categorias=categorias)


@auth_bp.post("/cambiar-rol")
@login_required
def cambiar_rol():
    rol = (request.form.get("rol") or "").upper()
    if not current_user.has_role(rol):
        flash("Tu cuenta no tiene habilitado ese modo.", "danger")
        return redirect(url_for("auth.gestionar_roles"))
    session["rol_activo"] = rol
    flash("Cambiaste al modo {}.".format(rol.lower()), "success")
    return redirect(_home_for(current_user))


@auth_bp.post("/logout")
@login_required
def logout():
    logout_user()
    session.pop("rol_activo", None)
    flash("Has cerrado sesión correctamente.", "info")
    return redirect(url_for("auth.login"))
