from typing import Optional

from flask import Blueprint, current_app, flash, jsonify, redirect, render_template, request, url_for
from flask_login import current_user, login_required
from pydantic import BaseModel, Field, ValidationError
from sqlalchemy import or_

from app.extensions.database import db
from app.models import Categoria, Demanda, Matching, Servicio, PerfilProfesional, Usuario, Ubicacion, Rol, EventoDemanda
from app.services.demanda_service import DemandaService
from app.services.matching_service import MatchingService
from app.utils.decorators import roles_required


demandas_bp = Blueprint("demandas", __name__, url_prefix="/demandas")


class DemandaRequest(BaseModel):
    categoria_id: int = Field(gt=0)
    servicio_id: Optional[int] = None
    titulo: str = Field(min_length=5, max_length=200)
    descripcion: str = Field(min_length=10)
    departamento: Optional[str] = Field(default="Ayacucho", max_length=100)
    provincia: Optional[str] = Field(default=None, max_length=100)
    ciudad: str = Field(min_length=2, max_length=100)
    distrito: str = Field(min_length=2, max_length=100)
    direccion: Optional[str] = None
    referencia: Optional[str] = None
    latitud: Optional[float] = Field(default=None, ge=-90, le=90)
    longitud: Optional[float] = Field(default=None, ge=-180, le=180)


@demandas_bp.route("/nueva", methods=["GET", "POST"])
@login_required
@roles_required("CLIENTE")
def nueva_demanda():
    categorias = Categoria.query.filter_by(activo=True).order_by(Categoria.nombre).all()
    servicios = Servicio.query.filter_by(activo=True).order_by(Servicio.nombre).all()
    if request.method == "POST":
        try:
            datos = {
                "categoria_id": request.form.get("categoria_id"),
                "servicio_id": request.form.get("servicio_id") or None,
                "titulo": request.form.get("titulo", ""),
                "descripcion": request.form.get("descripcion", ""),
                "departamento": request.form.get("departamento", "Ayacucho"),
                "provincia": request.form.get("provincia", ""),
                "ciudad": request.form.get("ciudad", ""),
                "distrito": request.form.get("distrito", ""),
                "direccion": request.form.get("direccion", ""),
                "referencia": request.form.get("referencia", ""),
                "latitud": request.form.get("latitud") or None,
                "longitud": request.form.get("longitud") or None,
            }
            resultado = DemandaService.crear_demanda(datos, cliente_id=current_user.id)
            demanda = db.session.get(Demanda, resultado["demanda_id"])
            flash("Solicitud publicada. Encontramos {} prestadores compatibles.".format(
                resultado["total_prestadores"]
            ), "success")
            return redirect(url_for("demandas.ver_matches", demanda_id=demanda.id))
        except ValueError as exc:
            flash(str(exc), "warning")
        except Exception:
            current_app.logger.exception("Error al registrar demanda")
            flash("No fue posible registrar la solicitud. Inténtalo nuevamente.", "danger")
    return render_template("demandas/nueva.html", categorias=categorias, servicios=servicios)


@demandas_bp.get("/mis-solicitudes")
@login_required
@roles_required("CLIENTE")
def mis_solicitudes():
    from sqlalchemy import func
    resumen = (db.session.query(Matching.demanda_id, func.count(Matching.id).label("total"))
               .group_by(Matching.demanda_id).subquery())
    filas = (db.session.query(Demanda, func.coalesce(resumen.c.total, 0).label("total_matches"))
             .outerjoin(resumen, resumen.c.demanda_id == Demanda.id)
             .filter(Demanda.cliente_id == current_user.id)
             .order_by(Demanda.created_at.desc()).all())
    return render_template("demandas/mis_solicitudes.html", solicitudes=filas)


@demandas_bp.post("/")
@login_required
@roles_required("CLIENTE")
def crear_demanda_api():
    try:
        payload = request.get_json(silent=True)
        if not isinstance(payload, dict):
            return jsonify({"success": False, "message": "Se requiere un objeto JSON válido."}), 400
        datos = DemandaRequest.model_validate(payload).model_dump()
        resultado = DemandaService.crear_demanda(datos, cliente_id=current_user.id)
        return jsonify({
            "success": True,
            "message": "Demanda registrada correctamente.",
            "data": {
                **resultado,
                "resultado_url": url_for("demandas.ver_matches", demanda_id=resultado["demanda_id"]),
            },
        }), 201
    except ValidationError as exc:
        return jsonify({"success": False, "message": "Error de validación.", "errors": exc.errors()}), 422
    except ValueError as exc:
        return jsonify({"success": False, "message": str(exc)}), 400
    except Exception:
        current_app.logger.exception("Error en API de creación de demanda")
        return jsonify({"success": False, "message": "Error interno al registrar la demanda."}), 500


@demandas_bp.post("/<int:demanda_id>/buscar-matches")
@login_required
@roles_required("CLIENTE")
def volver_a_buscar_matches(demanda_id):
    try:
        
        resultado = DemandaService.volver_a_buscar_matches(
            demanda_id, cliente_id=current_user.id, limite=20
        )
       
        return jsonify({
            "ok": True,
            "message": "Búsqueda actualizada.",
            "total_prestadores": resultado["total_prestadores"],
            "resultado_url": url_for("demandas.ver_matches", demanda_id=demanda_id),
        })
    except PermissionError as exc:
        return jsonify({"ok": False, "message": str(exc)}), 403
    except ValueError as exc:
        return jsonify({"ok": False, "message": str(exc)}), 400
    except Exception:
        current_app.logger.exception("Error al volver a buscar prestadores")
        return jsonify({"ok": False, "message": "No fue posible actualizar las coincidencias."}), 500


@demandas_bp.get("/cerca-de-mi")
@login_required
@roles_required("CLIENTE")
def mapa_cerca():
    categorias = Categoria.query.filter_by(activo=True).order_by(Categoria.nombre).all()
    return render_template("clientes/mapa_cerca.html", categorias=categorias)


@demandas_bp.get("/api/prestadores-cerca")
@login_required
@roles_required("CLIENTE")
def api_prestadores_cerca():
    try:
        lat = float(request.args.get("lat"))
        lon = float(request.args.get("lon"))
        radio_busqueda = max(1.0, min(100.0, float(request.args.get("radio", 15))))
        categoria_id = request.args.get("categoria_id", type=int)
        if not (-90 <= lat <= 90 and -180 <= lon <= 180):
            raise ValueError
    except (TypeError, ValueError):
        return jsonify({"ok": False, "message": "Coordenadas o radio de búsqueda no válidos."}), 400

    tiene_rol = or_(Usuario.rol == "PRESTADOR", Usuario.roles_rel.any(Rol.codigo == "PRESTADOR"))
    query = (
        db.session.query(PerfilProfesional, Usuario, Ubicacion)
        .join(Usuario, Usuario.id == PerfilProfesional.usuario_id)
        .join(Ubicacion, (Ubicacion.perfil_id == PerfilProfesional.id) & (Ubicacion.activo.is_(True)))
        .filter(
            Usuario.activo.is_(True), tiene_rol,
            PerfilProfesional.estado == "ACTIVO",
            Ubicacion.latitud.isnot(None), Ubicacion.longitud.isnot(None),
        )
    )
    proveedores = []
    for perfil, usuario, ubicacion in query.all():
        categorias_perfil = [c for c in perfil.categorias if c.activo]
        if categoria_id and not any(c.id == categoria_id for c in categorias_perfil):
            continue
        distancia = MatchingService.distancia_km(lat, lon, ubicacion.latitud, ubicacion.longitud)
        radio_atencion = float(ubicacion.radio_atencion_km or 10)
        if distancia > radio_busqueda or distancia > radio_atencion:
            continue
        categorias_data = [
            {"id": categoria.id, "nombre": categoria.nombre}
            for categoria in categorias_perfil
        ]
        proveedores.append({
            "perfil_id": perfil.id,
            "nombre": usuario.nombre_completo,
            "descripcion": perfil.descripcion or "",
            "ciudad": perfil.ciudad or ubicacion.provincia,
            "provincia": ubicacion.provincia,
            "distrito": ubicacion.distrito,
            "latitud": round(float(ubicacion.latitud), 3),
            "longitud": round(float(ubicacion.longitud), 3),
            "distancia_km": round(distancia, 2),
            "radio_atencion_km": radio_atencion,
            "puntuacion": float(perfil.puntuacion or 0),
            "categorias": categorias_data,
        })
    proveedores.sort(key=lambda item: item["distancia_km"])
    return jsonify({"ok": True, "total": len(proveedores), "prestadores": proveedores})


@demandas_bp.get("/<int:demanda_id>/matches")
@login_required
@roles_required("CLIENTE", "PRESTADOR", "ADMIN")
def ver_matches(demanda_id):
    demanda = db.session.get(Demanda, demanda_id)
    if not demanda:
        return jsonify({"ok": False, "message": "Demanda no encontrada."}), 404
    if not current_user.has_role("ADMIN") and demanda.cliente_id != current_user.id:
        return jsonify({"ok": False, "message": "No tienes permiso para consultar esta demanda."}), 403

    from app.models import PerfilProfesional, Usuario
    filas = (
        db.session.query(Matching, PerfilProfesional, Usuario)
        .join(PerfilProfesional, PerfilProfesional.id == Matching.perfil_id)
        .join(Usuario, Usuario.id == PerfilProfesional.usuario_id)
        .filter(Matching.demanda_id == demanda.id)
        .order_by(Matching.score.desc())
        .all()
    )
    candidatos = []
    for match, perfil, usuario in filas:
        candidatos.append({
            "matching_id": match.id,
            "nombre": "{} {}".format(usuario.nombres, usuario.apellidos).strip(),
            "telefono": usuario.telefono or "",
            "telefono_whatsapp": ("51" + "".join(ch for ch in (usuario.telefono or "") if ch.isdigit())
                                  if len("".join(ch for ch in (usuario.telefono or "") if ch.isdigit())) == 9
                                  else "".join(ch for ch in (usuario.telefono or "") if ch.isdigit())),
            "descripcion": perfil.descripcion,
            "ciudad": perfil.ciudad,
            "distrito": perfil.distrito,
            "puntuacion": float(perfil.puntuacion or 0),
            "trabajos_completados": perfil.trabajos_completados or 0,
            "score": float(match.score or 0),
            "distancia_km": float(match.distancia_km) if match.distancia_km is not None else None,
            "estado": match.estado,
        })
    eventos = (demanda.eventos.order_by(EventoDemanda.created_at.desc()).all()
               if hasattr(demanda, "eventos") else [])
    return render_template("demandas/resultado.html", demanda=demanda, matches=candidatos, eventos=eventos)


@demandas_bp.get("/mis-oportunidades")
@login_required
@roles_required("PRESTADOR")
def mis_oportunidades():
    perfil = current_user.perfil_profesional
    if perfil is None:
        flash("Completa primero tu perfil profesional.", "warning")
        return redirect(url_for("auth.gestionar_roles"))
    filas = (
        db.session.query(Matching, Demanda)
        .join(Demanda, Demanda.id == Matching.demanda_id)
        .filter(
            Matching.perfil_id == perfil.id,
            Demanda.estado.in_(["PUBLICADA", "EN_MATCHING", "EN_PROCESO"]),
            Matching.estado.in_(["PENDIENTE", "NOTIFICADO", "PROPUESTO", "ACEPTADO"]),
        )
        .order_by(Matching.score.desc(), Matching.created_at.desc())
        .all()
    )
    notificaciones = (EventoDemanda.query.filter_by(destinatario_id=current_user.id)
                      .order_by(EventoDemanda.created_at.desc()).limit(20).all())
    items = []
    for match, demanda in filas:
        telefono = demanda.cliente.telefono or ""
        digitos = "".join(ch for ch in telefono if ch.isdigit())
        whatsapp = ("51" + digitos) if len(digitos) == 9 else digitos
        items.append({"match": match, "demanda": demanda, "telefono_whatsapp": whatsapp})
    return render_template("demandas/oportunidades.html", items=items, notificaciones=notificaciones)
