from pathlib import Path
from datetime import datetime
from flask import Blueprint, render_template, request, jsonify, current_app, abort, send_from_directory, url_for
from flask_login import current_user
from werkzeug.utils import secure_filename
from uuid import uuid4
from PIL import Image, UnidentifiedImageError
from app.models import Categoria, Servicio
from app.services.prestador_service import PrestadorService
from app.services.certificacion_service import CertificacionService
from app.utils.decorators import roles_required

prestadores_bp = Blueprint("prestadores", __name__, url_prefix="/prestadores")


@prestadores_bp.get("/mi-perfil")
@roles_required("PRESTADOR")
def mi_perfil():
    perfil = current_user.perfil_profesional
    if not perfil:
        abort(404)
    categorias = Categoria.query.filter_by(activo=True).order_by(Categoria.nombre).all()
    servicios = Servicio.query.filter_by(activo=True).order_by(Servicio.nombre).all()
    servicios_por_categoria = []
    for categoria in categorias:
        lista = [servicio for servicio in servicios if servicio.categoria_id == categoria.id]
        if lista:
            servicios_por_categoria.append({"categoria": categoria, "servicios": lista})
    certificaciones = CertificacionService.listar_por_perfil(perfil.id)
    # PerfilServicio es la tabla puente: su id NO es el id del servicio del catálogo.
    servicios_seleccionados = [
        int(rel.servicio_id) for rel in perfil.servicios_asociados
    ]
    ubicacion = perfil.ubicacion

    return render_template(
        "prestador/perfil.html",
        perfil=perfil,
        now=datetime.utcnow(),
        categorias=categorias,
        servicios=servicios,
        servicios_por_categoria=servicios_por_categoria,
        servicios_seleccionados=servicios_seleccionados,
        ubicacion=ubicacion,
        certificaciones=certificaciones
    )


@prestadores_bp.get("/api/catalogo-servicios")
@roles_required("PRESTADOR")
def catalogo_servicios():
    """Catálogo activo agrupado por categoría para el selector del prestador."""
    categorias = Categoria.query.filter_by(activo=True).order_by(Categoria.nombre).all()
    resultado = []
    for categoria in categorias:
        lista = Servicio.query.filter_by(
            categoria_id=categoria.id, activo=True
        ).order_by(Servicio.nombre).all()
        if lista:
            resultado.append({
                "id": int(categoria.id),
                "nombre": categoria.nombre,
                "servicios": [{
                    "id": int(servicio.id),
                    "nombre": servicio.nombre,
                    "descripcion": servicio.descripcion or "",
                    "requiere_certificacion": bool(servicio.requiere_certificacion),
                } for servicio in lista]
            })
    return jsonify(ok=True, categorias=resultado)


@prestadores_bp.post("/api/sugerir-especialidades")
@roles_required("PRESTADOR")
def sugerir_especialidades():
    texto = (request.get_json(silent=True) or {}).get("texto", "").strip()
    try:
        from app.services.clasificador_service import ClasificadorService
        sugerencias = ClasificadorService.sugerir(texto, limite=12)
    except Exception:
        current_app.logger.exception("No se pudieron sugerir especialidades")
        sugerencias = []
    return jsonify(ok=True, sugerencias=sugerencias)


@prestadores_bp.post("/mi-perfil")
@roles_required("PRESTADOR")
def actualizar_mi_perfil():
    nueva_foto_path = None
    try:
        datos = request.form.to_dict() if request.form else (request.get_json(silent=True) or {})
        if request.form:
            datos["servicio_ids"] = request.form.getlist("servicio_ids")
            datos["categoria_ids"] = request.form.getlist("categoria_ids")
        perfil_actual = current_user.perfil_profesional
        if not perfil_actual:
            abort(404)
        foto_anterior = perfil_actual.foto_url
        foto = request.files.get("foto")
        nueva_foto_relativa = None
        if foto and foto.filename:
            extension = Path(secure_filename(foto.filename)).suffix.lower()
            if extension not in {".jpg", ".jpeg", ".png", ".webp"}:
                raise ValueError("La foto debe ser JPG, PNG o WEBP.")
            if foto.mimetype not in {"image/jpeg", "image/png", "image/webp"}:
                raise ValueError("El archivo seleccionado no parece ser una imagen válida.")
            try:
                foto.stream.seek(0)
                imagen = Image.open(foto.stream)
                if imagen.width * imagen.height > 20_000_000:
                    raise ValueError("La imagen tiene demasiada resolución. Reduce su tamaño e inténtalo nuevamente.")
                imagen.verify()
                foto.stream.seek(0)
            except (UnidentifiedImageError, OSError):
                raise ValueError("No se pudo validar la imagen. Selecciona un archivo JPG, PNG o WEBP real.")
            carpeta = Path(current_app.static_folder) / "uploads" / "perfiles"
            carpeta.mkdir(parents=True, exist_ok=True)
            nombre = "{}{}".format(uuid4().hex, extension)
            foto.save(carpeta / nombre)
            nueva_foto_path = carpeta / nombre
            nueva_foto_relativa = "uploads/perfiles/{}".format(nombre)
        perfil = PrestadorService.actualizar(perfil_actual.id, datos)
        if nueva_foto_relativa:
            perfil.foto_url = url_for("static", filename=nueva_foto_relativa)
        if str(datos.get("quitar_foto", "")).lower() in {"1", "true", "si"}:
            perfil.foto_url = None
        from app.extensions.database import db
        db.session.commit()
        if foto_anterior and foto_anterior != perfil.foto_url and "/static/uploads/perfiles/" in foto_anterior:
            try:
                nombre_anterior = Path(foto_anterior.rsplit("/", 1)[-1]).name
                (Path(current_app.static_folder) / "uploads" / "perfiles" / nombre_anterior).unlink(missing_ok=True)
            except OSError:
                current_app.logger.warning("No se pudo eliminar la foto anterior del prestador %s", current_user.id)
        return jsonify({
            "ok": True,
            "message": "Perfil actualizado.",
            "estado": perfil.estado,
            "foto_url": perfil.foto_url,
        })
    except ValueError as exc:
        if nueva_foto_path:
            nueva_foto_path.unlink(missing_ok=True)
        return jsonify({"ok": False, "message": str(exc)}), 400
    except Exception:
        if nueva_foto_path:
            nueva_foto_path.unlink(missing_ok=True)
        from app.extensions.database import db
        db.session.rollback()
        current_app.logger.exception("Error al actualizar el perfil del prestador %s", current_user.id)
        return jsonify({"ok": False, "message": "No se pudo guardar el perfil. Verifica los datos e inténtalo nuevamente."}), 500


@prestadores_bp.post("/certificaciones")
@roles_required("PRESTADOR")
def solicitar_certificacion():
    perfil = current_user.perfil_profesional
    if not perfil:
        abort(404)
    try:
        cert = CertificacionService.crear(
            perfil_id=perfil.id,
            datos=request.form,
            archivo=request.files.get("documento"),
            actor_id=current_user.id,
            ip=request.remote_addr,
            user_agent=request.user_agent.string,
        )
        return jsonify({
            "ok": True,
            "message": "Documento enviado. La certificación quedó pendiente de revisión.",
            "id": cert.id,
        }), 201
    except ValueError as exc:
        return jsonify({"ok": False, "message": str(exc)}), 400


@prestadores_bp.get("/certificaciones/<int:certificacion_id>/documento")
@roles_required("PRESTADOR")
def descargar_mi_documento(certificacion_id):
    cert = CertificacionService.obtener(certificacion_id)
    perfil = current_user.perfil_profesional
    if not perfil or cert.perfil_id != perfil.id:
        abort(403)
    return _enviar_documento(cert)


def _enviar_documento(cert):
    if not cert.documento_path:
        abort(404)
    relative = Path(cert.documento_path)
    if relative.is_absolute() or ".." in relative.parts or not relative.parts:
        abort(404)
    root = Path(current_app.config["PRIVATE_UPLOAD_FOLDER"]).resolve()
    directory = (root / relative.parent).resolve()
    try:
        directory.relative_to(root)
    except ValueError:
        abort(404)
    return send_from_directory(
        str(directory),
        relative.name,
        as_attachment=True,
        download_name=cert.documento_nombre or relative.name,
        mimetype=cert.documento_mime or "application/octet-stream",
    )
