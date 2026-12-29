import click
from flask import Flask, redirect, url_for, render_template, request, jsonify, session, send_from_directory
from flask_login import current_user
from werkzeug.middleware.proxy_fix import ProxyFix
from flask_wtf.csrf import CSRFError
from app.config import Config
from app.extensions.database import db, migrate
from app.extensions.login_manager import login_manager
from app.extensions.csrf import csrf
from app.extensions.oauth import init_oauth


def create_app(config_class=Config):
    app = Flask(__name__)
    app.config.from_object(config_class)
    # Hace que url_for(_external=True) respete HTTPS/host del proxy inverso.
    # Los valores X_* deben reflejar exactamente la topología del despliegue.
    app.wsgi_app = ProxyFix(
        app.wsgi_app,
        x_for=app.config.get("PROXY_FIX_X_FOR", 1),
        x_proto=app.config.get("PROXY_FIX_X_PROTO", 1),
        x_host=app.config.get("PROXY_FIX_X_HOST", 1),
        x_port=app.config.get("PROXY_FIX_X_PORT", 1),
        x_prefix=app.config.get("PROXY_FIX_X_PREFIX", 1),
    )
    if app.config.get("PREFERRED_URL_SCHEME") is None:
        app.config["PREFERRED_URL_SCHEME"] = "https" if app.config.get("SESSION_COOKIE_SECURE") else "http"

    db.init_app(app)
    migrate.init_app(app, db)
    login_manager.init_app(app)
    csrf.init_app(app)
    init_oauth(app)

    from app import models  # noqa: F401

    @login_manager.user_loader
    def load_user(user_id):
        from app.models import Usuario
        try:
            return db.session.get(Usuario, int(user_id))
        except (TypeError, ValueError):
            return None

    from app.routes.auth_routes import auth_bp
    from app.routes.admin_routes import admin_bp
    from app.routes.prestadores_routes import prestadores_bp
    from app.routes.certificaciones_routes import certificaciones_bp
    from app.routes.catalogo_routes import catalogo_bp
    from app.routes.servicios_routes import servicios_bp
    from app.routes.demandas_routes import demandas_bp
    from app.routes.ubicacion_routes import ubicacion_bp
    from app.routes.flujo_routes import flujo_bp
    from app.routes.pagos_routes import pagos_bp

    app.register_blueprint(auth_bp)
    app.register_blueprint(admin_bp)
    app.register_blueprint(prestadores_bp)
    app.register_blueprint(certificaciones_bp)
    app.register_blueprint(catalogo_bp)
    app.register_blueprint(servicios_bp)
    app.register_blueprint(demandas_bp)
    app.register_blueprint(ubicacion_bp)
    app.register_blueprint(flujo_bp)
    app.register_blueprint(pagos_bp)

    @app.get("/sw.js")
    def service_worker():
        response = send_from_directory(app.static_folder, "sw.js", mimetype="application/javascript")
        response.headers["Service-Worker-Allowed"] = "/"
        response.headers["Cache-Control"] = "no-cache, no-store, must-revalidate"
        return response

    @app.get("/manifest.webmanifest")
    def pwa_manifest():
        response = send_from_directory(app.static_folder, "manifest.webmanifest", mimetype="application/manifest+json")
        response.headers["Cache-Control"] = "no-cache"
        return response

    @app.get("/")
    def index():
        if current_user.is_authenticated:
            if current_user.has_role("ADMIN"):
                return redirect(url_for("admin.dashboard"))
            rol_activo = session.get("rol_activo", current_user.rol)
            if rol_activo == "PRESTADOR" and current_user.has_role("PRESTADOR"):
                return redirect(url_for("prestadores.mi_perfil"))
            return redirect(url_for("demandas.nueva_demanda"))
        from app.models import Categoria
        categorias = Categoria.query.filter_by(activo=True).order_by(Categoria.nombre).all()
        return render_template("landing.html", categorias=categorias)

    @app.errorhandler(CSRFError)
    def handle_csrf_error(error):
        message = "La sesión del formulario venció o el token CSRF no es válido. Recarga la página e inténtalo nuevamente."
        if request.is_json or request.headers.get("X-Requested-With") == "XMLHttpRequest":
            return jsonify({"ok": False, "message": message}), 400
        return render_template("errors/csrf.html", message=message), 400

    @app.errorhandler(403)
    def forbidden(error):
        return render_template("errors/403.html"), 403

    @app.errorhandler(404)
    def not_found(error):
        return render_template("errors/404.html"), 404

    @app.errorhandler(413)
    def too_large(error):
        message = "El archivo supera el tamaño máximo permitido."
        if request.is_json:
            return jsonify({"ok": False, "message": message}), 413
        return render_template("errors/413.html", message=message), 413

    @app.cli.command("certificaciones-vencidas")
    def sincronizar_certificaciones_vencidas():
        from app.services.certificacion_service import CertificacionService
        total = CertificacionService.sincronizar_vencimientos()
        click.echo("Certificaciones actualizadas: {}".format(total))

    @app.cli.command("generar-embeddings-prestadores")
    def generar_embeddings_prestadores():
        """Genera embeddings faltantes de perfiles profesionales."""
        from app.models import PerfilProfesional
        from app.services.embedding_service import EmbeddingService
        perfiles = PerfilProfesional.query.filter(
            PerfilProfesional.embedding.is_(None)
        ).all()
        total = 0
        for perfil in perfiles:
            descripcion = (perfil.descripcion or "").strip()
            if len(descripcion) < 10:
                continue
            perfil.embedding = EmbeddingService.generar_embedding(descripcion)
            total += 1
            if total % 25 == 0:
                db.session.commit()
        db.session.commit()
        click.echo("Embeddings generados: {}".format(total))

    @app.cli.command("regenerar-embeddings-marketplace")
    def regenerar_embeddings_marketplace():
        """Regenera todos los embeddings con el modelo configurado actualmente."""
        from app.models import Demanda, PerfilProfesional
        from app.services.embedding_service import EmbeddingService
        total_perfiles = total_demandas = 0
        for perfil in PerfilProfesional.query.all():
            descripcion = (perfil.descripcion or "").strip()
            if len(descripcion) >= 10:
                perfil.embedding = EmbeddingService.generar_embedding(descripcion)
                total_perfiles += 1
                if total_perfiles % 20 == 0:
                    db.session.commit()
        db.session.commit()
        for demanda in Demanda.query.all():
            texto = "{}. {}".format(demanda.titulo or "", demanda.descripcion or "").strip()
            if len(texto) >= 10:
                demanda.embedding = EmbeddingService.generar_embedding(texto)
                total_demandas += 1
                if total_demandas % 20 == 0:
                    db.session.commit()
        db.session.commit()
        click.echo("Embeddings regenerados: {} perfiles y {} demandas.".format(
            total_perfiles, total_demandas
        ))

    @app.cli.command("crear-admin")
    @click.option("--email", prompt="Correo del administrador")
    @click.option("--nombres", prompt="Nombres")
    @click.option("--apellidos", prompt="Apellidos")
    def crear_admin(email, nombres, apellidos):
        from app.models import Usuario
        email = email.strip().lower()
        if Usuario.query.filter_by(email=email).first():
            raise click.ClickException("Ya existe una cuenta con ese correo.")
        password = click.prompt("Contraseña (mínimo 12 caracteres)", hide_input=True, confirmation_prompt=True)
        if len(password) < 12:
            raise click.ClickException("La contraseña debe tener al menos 12 caracteres.")
        admin = Usuario(
            nombres=nombres.strip(),
            apellidos=apellidos.strip(),
            email=email,
            rol="ADMIN",
            activo=True,
        )
        admin.set_password(password)
        db.session.add(admin)
        db.session.flush()
        admin.add_role("ADMIN")
        db.session.commit()
        click.echo("Administrador creado correctamente.")

    return app


