from flask import Blueprint, jsonify, render_template, request, abort, current_app, send_from_directory
from flask_login import current_user
from pathlib import Path
from datetime import datetime
from decimal import Decimal, InvalidOperation
from uuid import uuid4
from werkzeug.utils import secure_filename
from sqlalchemy import or_
from app.extensions.database import db
from app.models import Demanda, Matching, PerfilProfesional, Usuario, EventoDemanda, Ubicacion, Contrato, Calificacion, PushSubscription
from app.utils.decorators import roles_required

flujo_bp = Blueprint("flujo", __name__)


def _enviar_push_usuario(usuario_id, titulo, cuerpo, url_destino):
    """Envía Web Push a los dispositivos registrados; no interrumpe el chat si falla."""
    public_key = current_app.config.get("VAPID_PUBLIC_KEY", "")
    private_key = current_app.config.get("VAPID_PRIVATE_KEY", "")
    if not public_key or not private_key:
        return
    try:
        from pywebpush import webpush, WebPushException
        import json
        suscripciones = PushSubscription.query.filter_by(usuario_id=usuario_id).all()
        for suscripcion in suscripciones:
            try:
                webpush(
                    subscription_info={"endpoint": suscripcion.endpoint, "keys": {"p256dh": suscripcion.p256dh, "auth": suscripcion.auth}},
                    data=json.dumps({"title": titulo, "body": cuerpo, "url": url_destino}, ensure_ascii=False),
                    vapid_private_key=private_key,
                    vapid_claims={"sub": current_app.config.get("VAPID_SUBJECT", "mailto:soporte@chamba.app")},
                    ttl=86400,
                )
            except WebPushException as exc:
                status = getattr(getattr(exc, "response", None), "status_code", None)
                if status in (404, 410):
                    db.session.delete(suscripcion)
                current_app.logger.warning("Web Push no entregado (%s): %s", status, exc)
        db.session.commit()
    except Exception:
        db.session.rollback()
        current_app.logger.exception("No se pudo procesar la notificación push")


def _evento(demanda_id, matching_id, destinatario_id, tipo, mensaje):
    db.session.add(EventoDemanda(
        demanda_id=demanda_id, matching_id=matching_id,
        remitente_id=current_user.id, destinatario_id=destinatario_id,
        tipo=tipo, mensaje=mensaje
    ))


@flujo_bp.post("/matches/<int:matching_id>/aceptar")
@roles_required("CLIENTE")
def aceptar_prestador(matching_id):
    # Bloqueamos ambas filas para impedir que dos prestadores sean asignados
    # simultáneamente a la misma demanda.
    match = Matching.query.filter_by(id=matching_id).with_for_update().first()
    if not match:
        abort(404)
    demanda = Demanda.query.filter_by(id=match.demanda_id).with_for_update().first()
    if not demanda:
        abort(404)
    if demanda.cliente_id != current_user.id:
        abort(403)
    if demanda.estado not in ("PUBLICADA", "EN_MATCHING") or match.estado not in ("PENDIENTE", "NOTIFICADO"):
        return jsonify(ok=False, message="La solicitud o la propuesta ya no está disponible."), 409
    # Una sola contratación activa por solicitud.
    otros = Matching.query.filter(Matching.demanda_id == demanda.id,
                                  Matching.id != match.id,
                                  Matching.estado == "ACEPTADO").all()
    if otros:
        return jsonify(ok=False, message="Ya seleccionaste a otro prestador."), 409
    payload = request.get_json(silent=True) or {}
    try:
        monto_acordado = Decimal(str(payload.get("monto") or "0"))
    except (InvalidOperation, TypeError, ValueError):
        return jsonify(ok=False, message="El monto acordado no es válido."), 400
    if not monto_acordado.is_finite() or monto_acordado < 0 or monto_acordado > Decimal("99999999"):
        return jsonify(ok=False, message="El monto acordado debe ser un importe positivo válido."), 400
    match.estado = "ACEPTADO"
    demanda.estado = "ASIGNADA"
    perfil = db.session.get(PerfilProfesional, match.perfil_id)
    if not perfil or perfil.estado != "ACTIVO":
        db.session.rollback()
        return jsonify(ok=False, message="El prestador ya no está disponible."), 409
    contrato = Contrato.query.filter_by(demanda_id=demanda.id).with_for_update().first()
    if contrato is None:
        contrato = Contrato(
            demanda_id=demanda.id, prestador_id=perfil.usuario_id,
            monto=monto_acordado, estado="ACEPTADO", fecha_inicio=None, fecha_fin=None
        )
        db.session.add(contrato)
    elif not contrato.calificacion:
        contrato.prestador_id = perfil.usuario_id
        contrato.monto = monto_acordado
        contrato.estado = "ACEPTADO"
        contrato.fecha_inicio = None
        contrato.fecha_fin = None
    _evento(demanda.id, match.id, perfil.usuario_id, "ACEPTACION",
            f"El cliente confirmó tu participación en «{demanda.titulo}». Coordinen el inicio del servicio.")
    db.session.commit()
    return jsonify(ok=True, message="Prestador confirmado. La solicitud quedó asignada.",
                   telefono=(perfil.usuario.telefono or ""))


@flujo_bp.post("/matches/<int:matching_id>/iniciar")
@roles_required("PRESTADOR")
def iniciar_servicio(matching_id):
    perfil = current_user.perfil_profesional
    match = Matching.query.filter_by(id=matching_id).with_for_update().first()
    if not perfil or not match or match.perfil_id != perfil.id:
        return jsonify(ok=False, message="No se encontró el servicio o no tienes permiso."), 404
    demanda = Demanda.query.filter_by(id=match.demanda_id).with_for_update().first()
    if not demanda or match.estado != "ACEPTADO":
        return jsonify(ok=False, message="Solo puedes iniciar un servicio confirmado."), 409

    # PENDIENTE pertenece a Matching, nunca al ciclo de vida de Demanda.
    # Si una instalación antigua dejó la demanda con ese valor, la aceptamos
    # únicamente si existe un matching ya aceptado y lo normalizamos al iniciar.
    estados_iniciables = {"ASIGNADA", "EN_PROCESO", "PENDIENTE"}
    if demanda.estado not in estados_iniciables:
        return jsonify(ok=False, message="La solicitud no está asignada a este prestador."), 409

    demanda.estado = "EN_PROCESO"
    contrato = Contrato.query.filter_by(demanda_id=demanda.id).with_for_update().first()
    if contrato is None:
        contrato = Contrato(
            demanda_id=demanda.id, prestador_id=perfil.usuario_id,
            monto=0, estado="EN_PROCESO", fecha_inicio=datetime.utcnow()
        )
        db.session.add(contrato)
    else:
        contrato.prestador_id = perfil.usuario_id
        contrato.estado = "EN_PROCESO"
        contrato.fecha_inicio = datetime.utcnow()
        contrato.fecha_fin = None
    _evento(demanda.id, match.id, demanda.cliente_id, "INICIO_SERVICIO",
            f"El prestador inició el servicio «{demanda.titulo}».")
    db.session.commit()
    return jsonify(ok=True, message="Servicio iniciado. El cliente ya puede ver el progreso actualizado.")


@flujo_bp.route("/matches/<int:matching_id>/mensajes", methods=["GET", "POST"])
@roles_required("CLIENTE", "PRESTADOR")
def conversacion_matching(matching_id):
    """Chat privado con adjuntos, estado de lectura y control de participantes."""
    match = db.session.get(Matching, matching_id)
    if not match:
        abort(404)
    demanda = db.session.get(Demanda, match.demanda_id)
    perfil = db.session.get(PerfilProfesional, match.perfil_id)
    prestador_id = perfil.usuario_id if perfil else None
    if current_user.id not in (demanda.cliente_id, prestador_id):
        abort(403)

    if request.method == "GET":
        mensajes = (EventoDemanda.query.filter_by(demanda_id=demanda.id, matching_id=match.id)
                    .filter(EventoDemanda.tipo.in_(["CONSULTA", "MENSAJE"]))
                    .order_by(EventoDemanda.created_at.asc()).all())
        for item in mensajes:
            if item.destinatario_id == current_user.id and not item.leido:
                item.leido = True
        db.session.commit()
        return jsonify(ok=True, mensajes=[{
            "id": m.id, "mensaje": m.mensaje or "", "tipo": m.tipo,
            "remitente": m.remitente.nombre_completo,
            "es_mio": m.remitente_id == current_user.id,
            "es_cliente": m.remitente_id == demanda.cliente_id,
            "leido": bool(m.leido) if m.remitente_id == current_user.id else False,
            "fecha": m.created_at.strftime("%d/%m/%Y %H:%M"),
            "archivo_nombre": m.archivo_nombre,
            "archivo_mime": m.archivo_mime,
            "archivo_url": f"/matches/{match.id}/mensajes/{m.id}/archivo" if m.archivo_path else None,
        } for m in mensajes])

    mensaje = (request.form.get("mensaje") or "").strip()
    archivo = request.files.get("archivo")
    if not mensaje and (not archivo or not archivo.filename):
        return jsonify(ok=False, message="Escribe un mensaje o adjunta un archivo."), 400
    if len(mensaje) > 2000:
        return jsonify(ok=False, message="El mensaje no puede superar 2000 caracteres."), 400

    relative_path = nombre_original = mime = None
    size = None
    if archivo and archivo.filename:
        nombre_original = secure_filename(archivo.filename)[:255]
        extension = Path(nombre_original).suffix.lower()
        if extension not in {".jpg", ".jpeg", ".png", ".webp", ".pdf"}:
            return jsonify(ok=False, message="Adjunta imágenes JPG, PNG, WEBP o documentos PDF."), 400
        contenido = archivo.read()
        size = len(contenido)
        if size > 8 * 1024 * 1024:
            return jsonify(ok=False, message="Cada archivo puede pesar como máximo 8 MB."), 400
        if not contenido:
            return jsonify(ok=False, message="El archivo está vacío."), 400
        import mimetypes
        mime = mimetypes.guess_type(nombre_original)[0] or "application/octet-stream"
        carpeta = Path(current_app.config["PRIVATE_UPLOAD_FOLDER"]) / "conversaciones" / str(match.id)
        carpeta.mkdir(parents=True, exist_ok=True)
        nombre_guardado = f"{uuid4().hex}{extension}"
        (carpeta / nombre_guardado).write_bytes(contenido)
        relative_path = f"conversaciones/{match.id}/{nombre_guardado}"

    destinatario = prestador_id if current_user.id == demanda.cliente_id else demanda.cliente_id
    db.session.add(EventoDemanda(
        demanda_id=demanda.id, matching_id=match.id, remitente_id=current_user.id,
        destinatario_id=destinatario, tipo="MENSAJE", mensaje=mensaje,
        archivo_path=relative_path, archivo_nombre=nombre_original,
        archivo_mime=mime, archivo_size=size
    ))
    db.session.commit()
    _enviar_push_usuario(
        destinatario,
        f"Nuevo mensaje de {current_user.nombre_completo}",
        (mensaje[:150] if mensaje else "Te ha enviado un archivo."),
        f"/matches/{match.id}/mensajes",
    )
    return jsonify(ok=True, message="Mensaje enviado.")


@flujo_bp.get("/matches/<int:matching_id>/mensajes/<int:evento_id>/archivo")
@roles_required("CLIENTE", "PRESTADOR")
def descargar_adjunto_conversacion(matching_id, evento_id):
    match = db.session.get(Matching, matching_id)
    evento = db.session.get(EventoDemanda, evento_id)
    if not match or not evento or evento.matching_id != match.id:
        abort(404)
    perfil = db.session.get(PerfilProfesional, match.perfil_id)
    participantes = {match.demanda.cliente_id, perfil.usuario_id if perfil else None}
    if current_user.id not in participantes or not evento.archivo_path:
        abort(404)
    relative = Path(evento.archivo_path)
    if relative.is_absolute() or ".." in relative.parts:
        abort(404)
    root = Path(current_app.config["PRIVATE_UPLOAD_FOLDER"]).resolve()
    directory = (root / relative.parent).resolve()
    try:
        directory.relative_to(root)
    except ValueError:
        abort(404)
    return send_from_directory(str(directory), relative.name, as_attachment=True,
                               download_name=evento.archivo_nombre or relative.name,
                               mimetype=evento.archivo_mime or "application/octet-stream")


@flujo_bp.get("/api/mensajes/no-leidos")
@roles_required("CLIENTE", "PRESTADOR")
def mensajes_no_leidos():
    from sqlalchemy import func
    filas = (db.session.query(EventoDemanda.matching_id, func.count(EventoDemanda.id))
        .filter(EventoDemanda.destinatario_id == current_user.id,
                EventoDemanda.leido.is_(False),
                EventoDemanda.tipo.in_(["MENSAJE", "CONSULTA"]))
        .group_by(EventoDemanda.matching_id).all())
    return jsonify(ok=True, conteos={str(match_id): total for match_id, total in filas})


@flujo_bp.post("/matches/<int:matching_id>/cancelar-servicio")
@roles_required("PRESTADOR")
def cancelar_servicio_prestador(matching_id):
    try:
        perfil = current_user.perfil_profesional
        match = Matching.query.filter_by(id=matching_id).with_for_update().first()
        if not perfil or not match or match.perfil_id != perfil.id:
            return jsonify(ok=False, message="No se encontró el servicio o no tienes permiso."), 404
        demanda = Demanda.query.filter_by(id=match.demanda_id).with_for_update().first()
        if not demanda:
            return jsonify(ok=False, message="No se encontró la demanda asociada."), 404

        if match.estado != "ACEPTADO" or demanda.estado not in ("ASIGNADA", "EN_PROCESO"):
            return jsonify(ok=False, message="El servicio ya no está activo o no figura como confirmado."), 409

        data = request.get_json(silent=True) or {}
        motivo = str(data.get("motivo") or "").strip()
        if len(motivo) < 5:
            return jsonify(ok=False, message="Indica brevemente el motivo de la cancelación."), 400

        # Se actualiza la relación confirmada y se devuelve la demanda al estado
        # publicable para que el cliente pueda elegir otro prestador.
        match.estado = "RECHAZADO"
        contrato = Contrato.query.filter_by(demanda_id=demanda.id).first()
        if contrato and not contrato.calificacion:
            contrato.estado = "CANCELADO"
            contrato.fecha_fin = datetime.utcnow()
        demanda.estado = "PUBLICADA"
        # El contrato cancelado no debe quedar como PENDIENTE: el siguiente matching
        # creará/actualizará una nueva asignación y el estado se sincronizará al iniciar.
        db.session.add(EventoDemanda(
            demanda_id=demanda.id,
            matching_id=match.id,
            remitente_id=current_user.id,
            destinatario_id=demanda.cliente_id,
            tipo="CANCELACION_PRESTADOR",
            mensaje="El prestador canceló el servicio. Motivo: {}. La demanda vuelve a estar disponible.".format(motivo)
        ))
        db.session.commit()
        return jsonify(ok=True, message="Servicio cancelado. La demanda volvió a estar disponible para otros prestadores.")
    except Exception:
        db.session.rollback()
        current_app.logger.exception("Error al cancelar servicio del matching %s", matching_id)
        return jsonify(ok=False, message="No fue posible cancelar el servicio. Revisa el estado de la demanda e inténtalo nuevamente."), 500


@flujo_bp.get("/push/public-key")
@roles_required("CLIENTE", "PRESTADOR")
def push_public_key():
    return jsonify(ok=True, publicKey=current_app.config.get("VAPID_PUBLIC_KEY", ""))


@flujo_bp.post("/push/suscribir")
@roles_required("CLIENTE", "PRESTADOR")
def push_suscribir():
    data = request.get_json(silent=True) or {}
    subscription = data.get("subscription") or {}
    keys = subscription.get("keys") or {}
    endpoint = str(subscription.get("endpoint") or "").strip()
    p256dh, auth = str(keys.get("p256dh") or ""), str(keys.get("auth") or "")
    if not endpoint.startswith("https://") or not p256dh or not auth:
        return jsonify(ok=False, message="La suscripción del dispositivo no es válida."), 400
    item = PushSubscription.query.filter_by(endpoint=endpoint).first()
    if item is None:
        item = PushSubscription(usuario_id=current_user.id, endpoint=endpoint, p256dh=p256dh, auth=auth)
        db.session.add(item)
    else:
        item.usuario_id, item.p256dh, item.auth = current_user.id, p256dh, auth
    item.user_agent = (request.user_agent.string or "")[:500]
    db.session.commit()
    return jsonify(ok=True)


@flujo_bp.post("/push/desuscribir")
@roles_required("CLIENTE", "PRESTADOR")
def push_desuscribir():
    data = request.get_json(silent=True) or {}
    endpoint = str(data.get("endpoint") or "")
    PushSubscription.query.filter_by(usuario_id=current_user.id, endpoint=endpoint).delete()
    db.session.commit()
    return jsonify(ok=True)


@flujo_bp.get("/notificaciones/api")
@roles_required("CLIENTE", "PRESTADOR")
def mis_notificaciones():
    avisos = (EventoDemanda.query.filter_by(destinatario_id=current_user.id, leido=False)
              .order_by(EventoDemanda.created_at.desc()).limit(15).all())
    payload = []
    for aviso in avisos:
        demanda = db.session.get(Demanda, aviso.demanda_id)
        es_cliente = bool(demanda and demanda.cliente_id == current_user.id)
        if aviso.matching_id:
            destino = (f"/demandas/{aviso.demanda_id}/matches?abrir_chat={aviso.matching_id}#solicitud-detalle"
                       if es_cliente else f"/demandas/mis-oportunidades?matching_id={aviso.matching_id}&abrir_chat=1#oportunidad-{aviso.matching_id}")
        else:
            destino = "/demandas/mis-solicitudes" if es_cliente else "/demandas/mis-oportunidades"
        payload.append({
            "id": aviso.id, "tipo": aviso.tipo, "mensaje": aviso.mensaje,
            "fecha": aviso.created_at.strftime("%d/%m/%Y %H:%M"),
            "demanda_id": aviso.demanda_id, "matching_id": aviso.matching_id,
            "url": destino,
        })
    # No marcar como leído aquí: se hace únicamente cuando el usuario abre el aviso.
    return jsonify(ok=True, notificaciones=payload)


@flujo_bp.post("/notificaciones/<int:evento_id>/leer")
@roles_required("CLIENTE", "PRESTADOR")
def marcar_notificacion_leida(evento_id):
    aviso = EventoDemanda.query.filter_by(id=evento_id, destinatario_id=current_user.id).first()
    if not aviso:
        abort(404)
    aviso.leido = True
    db.session.commit()
    return jsonify(ok=True)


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
        if d.estado not in ("ASIGNADA", "EN_PROCESO", "COMPLETADA"):
            continue
        accepted = Matching.query.filter_by(demanda_id=d.id, estado="ACEPTADO").first()
        if not accepted:
            continue
        perfil = db.session.get(PerfilProfesional, accepted.perfil_id)
        ubicacion = perfil.ubicacion if perfil else None
        if ubicacion and ubicacion.latitud is not None and ubicacion.longitud is not None:
            points.append({
                "id": f"p-{d.id}", "tipo": "prestador",
                "estado": "SERVICIO_CONCLUIDO" if d.estado == "COMPLETADA" else ("SERVICIO_ASIGNADO" if d.estado == "ASIGNADA" else "EN_SERVICIO"),
                "titulo": d.titulo, "servicio": d.servicio.nombre if d.servicio else d.categoria.nombre,
                "lat": float(ubicacion.latitud), "lon": float(ubicacion.longitud),
                "prestador": perfil.usuario.nombre_completo,
            })
    return jsonify(ok=True, points=points,
                   resumen={
                       "publicadas": sum(1 for d in demandas if d.estado in ("PUBLICADA","EN_MATCHING")),
                       "confirmadas": sum(1 for d in demandas if d.estado == "ASIGNADA"),
                       "en_proceso": sum(1 for d in demandas if d.estado == "EN_PROCESO"),
                       "concluidas": sum(1 for d in demandas if d.estado == "COMPLETADA"),
                       "canceladas": sum(1 for d in demandas if d.estado == "CANCELADA"),
                   })


@flujo_bp.post("/demandas/<int:demanda_id>/completar")
@roles_required("CLIENTE")
def completar_demanda(demanda_id):
    demanda = Demanda.query.filter_by(id=demanda_id, cliente_id=current_user.id).with_for_update().first()
    if not demanda:
        abort(404)
    if demanda.estado != "EN_PROCESO":
        return jsonify(ok=False, message="Solo puedes concluir una solicitud en proceso."), 409

    match = Matching.query.filter_by(demanda_id=demanda.id, estado="ACEPTADO").with_for_update().first()
    contrato = Contrato.query.filter_by(demanda_id=demanda.id).with_for_update().first()
    if not match or not contrato:
        return jsonify(ok=False, message="No se encontró una contratación activa para finalizar este servicio."), 409

    demanda.estado = "COMPLETADA"
    contrato.estado = "COMPLETADO"
    contrato.fecha_fin = datetime.utcnow()
    if match:
        perfil = db.session.get(PerfilProfesional, match.perfil_id)
        if perfil:
            perfil.trabajos_completados = (perfil.trabajos_completados or 0) + 1
        if perfil:
            _evento(demanda.id, match.id, perfil.usuario_id, "CIERRE",
                    f"El cliente marcó como concluido el servicio «{demanda.titulo}».")
    db.session.commit()
    return jsonify(ok=True, message="Servicio marcado como concluido. Ya puedes calificar al prestador.")


@flujo_bp.post("/demandas/<int:demanda_id>/calificar")
@roles_required("CLIENTE")
def calificar_servicio(demanda_id):
    demanda = db.session.get(Demanda, demanda_id)
    if not demanda or demanda.cliente_id != current_user.id:
        abort(404)
    if demanda.estado != "COMPLETADA":
        return jsonify(ok=False, message="Primero debes concluir el servicio."), 409
    contrato = Contrato.query.filter_by(demanda_id=demanda.id).with_for_update().first()
    if not contrato:
        return jsonify(ok=False, message="No se encontró la contratación asociada."), 409
    if Calificacion.query.filter_by(contrato_id=contrato.id).first():
        return jsonify(ok=False, message="Este servicio ya fue calificado."), 409
    data = request.get_json(silent=True) or {}
    try:
        estrellas = int(data.get("estrellas", 0))
    except (TypeError, ValueError):
        estrellas = 0
    comentario = str(data.get("comentario") or "").strip()
    if estrellas < 1 or estrellas > 5:
        return jsonify(ok=False, message="Selecciona una calificación de 1 a 5 estrellas."), 400
    if len(comentario) > 1000:
        return jsonify(ok=False, message="El comentario no puede superar 1000 caracteres."), 400
    anteriores = Calificacion.query.filter_by(prestador_id=contrato.prestador_id).all()
    rating = Calificacion(contrato_id=contrato.id, cliente_id=current_user.id,
                          prestador_id=contrato.prestador_id, estrellas=estrellas,
                          comentario=comentario)
    db.session.add(rating)
    perfil = PerfilProfesional.query.filter_by(usuario_id=contrato.prestador_id).with_for_update().first()
    if perfil:
        total = sum(x.estrellas for x in anteriores) + estrellas
        perfil.puntuacion = round(total / (len(anteriores) + 1), 2)
    try:
        db.session.commit()
    except Exception:
        db.session.rollback()
        current_app.logger.exception("No se pudo registrar la calificación del contrato %s", contrato.id)
        return jsonify(ok=False, message="Este servicio ya fue calificado o no se pudo registrar la operación."), 409
    return jsonify(ok=True, message="¡Gracias! Tu calificación fue registrada.")
