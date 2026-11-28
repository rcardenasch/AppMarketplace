from flask import Blueprint, render_template, request, jsonify
from flask_login import current_user
from app.services.catalogo_service import CatalogoService
from app.utils.decorators import roles_required

catalogo_bp = Blueprint("catalogo", __name__)


def _audit_args():
    return {
        "actor_id": current_user.id,
        "ip": request.remote_addr,
        "user_agent": request.user_agent.string,
    }


@catalogo_bp.get("/catalogo")
def catalogo_publico():
    return render_template(
        "catalogo.html",
        categorias=CatalogoService.listar_categorias(solo_activas=True),
        servicios=CatalogoService.listar_servicios(solo_activos=True),
    )


@catalogo_bp.get("/admin/categorias")
@roles_required("ADMIN")
def categorias():
    return render_template("admin/categorias.html",
                           categorias=CatalogoService.listar_categorias())


@catalogo_bp.post("/admin/categorias")
@roles_required("ADMIN")
def guardar_categoria():
    try:
        categoria = CatalogoService.guardar_categoria(
            request.get_json(silent=True) or {}, **_audit_args()
        )
        return jsonify({"ok": True, "message": "Categoría guardada.",
                        "id": categoria.id}), 201
    except ValueError as exc:
        return jsonify({"ok": False, "message": str(exc)}), 400


@catalogo_bp.put("/admin/categorias/<int:categoria_id>")
@roles_required("ADMIN")
def actualizar_categoria(categoria_id):
    try:
        categoria = CatalogoService.guardar_categoria(
            request.get_json(silent=True) or {},
            categoria_id=categoria_id, **_audit_args()
        )
        return jsonify({"ok": True, "message": "Categoría actualizada.",
                        "id": categoria.id})
    except ValueError as exc:
        return jsonify({"ok": False, "message": str(exc)}), 400


@catalogo_bp.patch("/admin/categorias/<int:categoria_id>/estado")
@roles_required("ADMIN")
def cambiar_estado_categoria(categoria_id):
    try:
        categoria = CatalogoService.cambiar_estado_categoria(
            categoria_id,
            (request.get_json(silent=True) or {}).get("activo"),
            **_audit_args()
        )
        return jsonify({"ok": True, "message": "Estado actualizado.",
                        "activo": categoria.activo})
    except ValueError as exc:
        return jsonify({"ok": False, "message": str(exc)}), 400



@catalogo_bp.delete("/admin/categorias/<int:categoria_id>")
@roles_required("ADMIN")
def eliminar_categoria(categoria_id):
    try:
        CatalogoService.eliminar_categoria(categoria_id, **_audit_args())
        return jsonify({
            "ok": True,
            "message": "Categoría desactivada para conservar el historial.",
        })
    except ValueError as exc:
        return jsonify({"ok": False, "message": str(exc)}), 400
