from flask import Blueprint, jsonify, render_template, request, abort
from flask_login import current_user
from sqlalchemy import or_
from app.extensions.database import db
from app.models import Demanda, Matching, PerfilProfesional, Usuario, EventoDemanda, Ubicacion
from app.utils.decorators import roles_required

flujo_bp = Blueprint("flujo", __name__)


def _evento(demanda_id, matching_id, destinatario_id, tipo, mensaje):
    db.session.add(EventoDemanda(
        demanda_id=demanda_id, matching_id=matching_id,
        remitente_id=current_user.id, destinatario_id=destinatario_id,
        tipo=tipo, mensaje=mensaje
    ))


@flujo_bp.post("/matches/<int:matching_id>/proponer")
@roles_required("PRESTADOR")
def proponer_servicio(matching_id):
    perfil = current_user.perfil_profesional
    match = db.session.get(Matching, matching_id)
    if not perfil or not match or match.perfil_id != perfil.id:
        abort(404)
    demanda = db.session.get(Demanda, match.demanda_id)
    if demanda.estado not in ("PUBLICADA", "EN_MATCHING") or match.estado not in ("PENDIENTE", "NOTIFICADO"):
        return jsonify(ok=False, message="Esta oportunidad ya no está disponible."), 409
    match.estado = "PROPUESTO"
    _evento(demanda.id, match.id, demanda.cliente_id, "PROPUESTA",
            f"{current_user.nombre_completo} está interesado en atender tu solicitud «{demanda.titulo}».")
    db.session.commit()
    return jsonify(ok=True, message="Interés enviado al cliente. Te avisaremos cuando responda.")


@flujo_bp.post("/matches/<int:matching_id>/consultar")
@roles_required("PRESTADOR")
def consultar_detalles(matching_id):
    perfil = current_user.perfil_profesional
    match = db.session.get(Matching, matching_id)
    if not perfil or not match or match.perfil_id != perfil.id:
        abort(404)
    demanda = db.session.get(Demanda, match.demanda_id)
    if demanda.estado not in ("PUBLICADA", "EN_MATCHING", "EN_PROCESO"):
        return jsonify(ok=False, message="La solicitud ya no admite consultas."), 409
    data = request.get_json(silent=True) or {}
    mensaje = (data.get("mensaje") or "").strip()
    if len(mensaje) < 5 or len(mensaje) > 1000:
        return jsonify(ok=False, message="Escribe una consulta de entre 5 y 1000 caracteres."), 400
    _evento(demanda.id, match.id, demanda.cliente_id, "CONSULTA", mensaje)
    db.session.commit()
    return jsonify(ok=True, message="Consulta enviada al cliente.")


@flujo_bp.post("/matches/<int:matching_id>/aceptar")
@roles_required("CLIENTE")
def aceptar_prestador(matching_id):
    match = db.session.get(Matching, matching_id)
    if not match:
        abort(404)
    demanda = db.session.get(Demanda, match.demanda_id)
    if demanda.cliente_id != current_user.id:
        abort(403)
    if demanda.estado not in ("PUBLICADA", "EN_MATCHING") or match.estado != "PROPUESTO":
        return jsonify(ok=False, message="La solicitud o la propuesta ya no está disponible."), 409
    # Una sola contratación activa por solicitud.
    otros = Matching.query.filter(Matching.demanda_id == demanda.id,
                                  Matching.id != match.id,
                                  Matching.estado == "ACEPTADO").all()
    if otros:
        return jsonify(ok=False, message="Ya seleccionaste a otro prestador."), 409
    match.estado = "ACEPTADO"
    demanda.estado = "EN_PROCESO"
    perfil = db.session.get(PerfilProfesional, match.perfil_id)
    _evento(demanda.id, match.id, perfil.usuario_id, "ACEPTACION",
            f"El cliente confirmó tu participación en «{demanda.titulo}». Ya pueden coordinar directamente.")
    db.session.commit()
    return jsonify(ok=True, message="Prestador confirmado. Ya puedes contactarlo directamente.",
                   telefono=(perfil.usuario.telefono or ""))


@flujo_bp.post("/eventos/<int:evento_id>/responder")
@roles_required("CLIENTE", "PRESTADOR")
def responder_evento(evento_id):
    evento = db.session.get(EventoDemanda, evento_id)
    if not evento or evento.destinatario_id != current_user.id:
        abort(404)
    if evento.tipo not in ("CONSULTA", "MENSAJE"):
        return jsonify(ok=False, message="Este aviso no admite respuesta."), 400
    data = request.get_json(silent=True) or {}
    mensaje = (data.get("mensaje") or "").strip()
    if len(mensaje) < 2 or len(mensaje) > 1000:
        return jsonify(ok=False, message="Escribe una respuesta de entre 2 y 1000 caracteres."), 400
    _evento(evento.demanda_id, evento.matching_id, evento.remitente_id, "MENSAJE", mensaje)
    evento.leido = True
    db.session.commit()
    return jsonify(ok=True, message="Respuesta enviada.")


@flujo_bp.get("/notificaciones/api")
@roles_required("CLIENTE", "PRESTADOR")
def mis_notificaciones():
    avisos = (EventoDemanda.query.filter_by(destinatario_id=current_user.id, leido=False)
              .order_by(EventoDemanda.created_at.desc()).limit(15).all())
    payload = [{
        "id": aviso.id, "tipo": aviso.tipo,
        "mensaje": aviso.mensaje,
        "fecha": aviso.created_at.strftime("%d/%m/%Y %H:%M"),
    } for aviso in avisos]
    for aviso in avisos:
        aviso.leido = True
    if avisos:
        db.session.commit()
    return jsonify(ok=True, notificaciones=payload)


@flujo_bp.get("/admin/monitoreo")
@roles_required("ADMIN")
def monitoreo_admin():
    return render_template("admin/monitoreo.html")


@flujo_bp.get("/admin/api/monitoreo")
@roles_required("ADMIN")
def api_monitoreo():
    demandas = Demanda.query.order_by(Demanda.created_at.desc()).limit(1000).all()
    points = []
    for d in demandas:
        if d.latitud is None or d.longitud is None:
            continue
        accepted = Matching.query.filter_by(demanda_id=d.id, estado="ACEPTADO").first()
        perfil = db.session.get(PerfilProfesional, accepted.perfil_id) if accepted else None
        provider = perfil.usuario if perfil else None
        points.append({
            "id": d.id, "tipo": "demanda", "estado": d.estado,
            "titulo": d.titulo, "servicio": d.servicio.nombre if d.servicio else d.categoria.nombre,
            "lat": float(d.latitud), "lon": float(d.longitud),
            "cliente": d.cliente.nombre_completo,
            "prestador": provider.nombre_completo if provider else None,
            "telefono": provider.telefono if provider else None,
            "fecha": d.created_at.isoformat() if d.created_at else None,
        })
    # Ubicación aproximada del prestador asociado a un servicio en curso.
    for d in demandas:
        if d.estado not in ("EN_PROCESO", "COMPLETADA"):
            continue
        accepted = Matching.query.filter_by(demanda_id=d.id, estado="ACEPTADO").first()
        if not accepted:
            continue
        perfil = db.session.get(PerfilProfesional, accepted.perfil_id)
        ubicacion = perfil.ubicacion if perfil else None
        if ubicacion and ubicacion.latitud is not None and ubicacion.longitud is not None:
            points.append({
                "id": f"p-{d.id}", "tipo": "prestador",
                "estado": "SERVICIO_CONCLUIDO" if d.estado == "COMPLETADA" else "EN_SERVICIO",
                "titulo": d.titulo, "servicio": d.servicio.nombre if d.servicio else d.categoria.nombre,
                "lat": float(ubicacion.latitud), "lon": float(ubicacion.longitud),
                "prestador": perfil.usuario.nombre_completo,
            })
    return jsonify(ok=True, points=points,
                   resumen={
                       "publicadas": sum(1 for d in demandas if d.estado in ("PUBLICADA","EN_MATCHING")),
                       "en_proceso": sum(1 for d in demandas if d.estado == "EN_PROCESO"),
                       "concluidas": sum(1 for d in demandas if d.estado == "COMPLETADA"),
                       "canceladas": sum(1 for d in demandas if d.estado == "CANCELADA"),
                   })


@flujo_bp.post("/demandas/<int:demanda_id>/completar")
@roles_required("CLIENTE")
def completar_demanda(demanda_id):
    demanda = db.session.get(Demanda, demanda_id)
    if not demanda or demanda.cliente_id != current_user.id:
        abort(404)
    if demanda.estado != "EN_PROCESO":
        return jsonify(ok=False, message="Solo puedes concluir una solicitud en proceso."), 409
    demanda.estado = "COMPLETADA"
    match = Matching.query.filter_by(demanda_id=demanda.id, estado="ACEPTADO").first()
    if match:
        perfil = db.session.get(PerfilProfesional, match.perfil_id)
        if perfil:
            perfil.trabajos_completados = (perfil.trabajos_completados or 0) + 1
        if perfil:
            _evento(demanda.id, match.id, perfil.usuario_id, "CIERRE",
                    f"El cliente marcó como concluido el servicio «{demanda.titulo}».")
    db.session.commit()
    return jsonify(ok=True, message="Servicio marcado como concluido. Ya puedes calificar al prestador.")
