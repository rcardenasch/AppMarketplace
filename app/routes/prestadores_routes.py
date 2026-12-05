from pathlib import Path
from flask import Blueprint, render_template, request, jsonify, current_app, abort, send_from_directory
from flask_login import current_user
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
    try:
        datos = request.get_json(silent=True) or {}
        perfil = PrestadorService.actualizar(current_user.perfil_profesional.id, datos)
        return jsonify({
            "ok": True,
            "message": "Perfil actualizado.",
            "estado": perfil.estado,
        })
    except ValueError as exc:
        return jsonify({"ok": False, "message": str(exc)}), 400
    except Exception:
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
