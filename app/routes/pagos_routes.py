import hashlib
import hmac
import json
import urllib.error
import urllib.request
from datetime import datetime, timedelta
from decimal import Decimal

from flask import Blueprint, current_app, jsonify, render_template, request, url_for
from flask_login import current_user, login_required

from app.extensions.database import db
from app.extensions.csrf import csrf
from app.models import Pago, Contrato, PerfilProfesional, Demanda

pagos_bp = Blueprint("pagos", __name__, url_prefix="/pagos")
PLANES = {"PROFESIONAL": Decimal("29.00"), "PRO": Decimal("59.00")}


def _mercadopago_request(path, payload=None, method="GET"):
    token = current_app.config.get("MERCADOPAGO_ACCESS_TOKEN")
    if not token:
        raise RuntimeError("La pasarela todavía no está configurada. Contacta con administración.")
    data = json.dumps(payload).encode("utf-8") if payload is not None else None
    req = urllib.request.Request(
        "https://api.mercadopago.com" + path, data=data, method=method,
        headers={"Authorization": "Bearer " + token, "Content-Type": "application/json"}
    )
    try:
        with urllib.request.urlopen(req, timeout=20) as response:
            return json.loads(response.read().decode("utf-8"))
    except urllib.error.HTTPError as exc:
        detail = exc.read().decode("utf-8", errors="ignore")
        current_app.logger.error("Mercado Pago HTTP %s: %s", exc.code, detail[:1000])
        raise RuntimeError("La pasarela no pudo procesar la operación. Inténtalo nuevamente.")
    except Exception as exc:
        current_app.logger.exception("Error de conexión con Mercado Pago")
        raise RuntimeError("No fue posible conectar con la pasarela de pagos.") from exc


@pagos_bp.get("/planes")
@login_required
def planes():
    contratos_pendientes = []
    if current_user.has_role("CLIENTE"):
        contratos_pendientes = (Contrato.query.join(Demanda, Demanda.id == Contrato.demanda_id)
            .filter(Demanda.cliente_id == current_user.id)
            .filter(Contrato.monto > 0, Contrato.pagado.is_(False), Contrato.estado != "CANCELADO")
            .order_by(Contrato.created_at.desc()).all())
    perfil = current_user.perfil_profesional
    return render_template("pagos/planes.html", planes=PLANES,
                           contratos=contratos_pendientes, perfil=perfil)


@pagos_bp.post("/crear-preferencia")
@login_required
def crear_preferencia():
    payload = request.get_json(silent=True) or {}
    tipo = (payload.get("tipo") or "").upper()
    contrato = None
    if tipo == "PREMIUM":
        if not current_user.has_role("PRESTADOR") or not current_user.perfil_profesional:
            return jsonify(ok=False, message="El plan Premium está disponible para prestadores."), 403
        plan = (payload.get("plan") or "").upper()
        if plan not in PLANES:
            return jsonify(ok=False, message="Selecciona un plan válido."), 400
        monto = PLANES[plan]
        descripcion = "Suscripción mensual AppMarketplace " + plan.title()
    elif tipo == "SERVICIO":
        if not current_user.has_role("CLIENTE"):
            return jsonify(ok=False, message="Solo el cliente puede pagar este servicio."), 403
        try:
            contrato_id = int(payload.get("contrato_id"))
        except (TypeError, ValueError):
            return jsonify(ok=False, message="Contrato no válido."), 400
        contrato = Contrato.query.join(Demanda, Demanda.id == Contrato.demanda_id).filter(
            Contrato.id == contrato_id
        ).first()
        if not contrato or contrato.demanda.cliente_id != current_user.id:
            return jsonify(ok=False, message="No se encontró el contrato para tu cuenta."), 404
        if contrato.pagado:
            return jsonify(ok=False, message="Este servicio ya figura como pagado."), 409
        if Decimal(contrato.monto or 0) <= 0:
            return jsonify(ok=False, message="El contrato no tiene un importe acordado válido."), 400
        monto = Decimal(contrato.monto)
        descripcion = "Pago de servicio AppMarketplace #" + str(contrato.id)
    else:
        return jsonify(ok=False, message="Tipo de pago no válido."), 400

    if not current_app.config.get("MERCADOPAGO_ACCESS_TOKEN"):
        return jsonify(ok=False, message="La pasarela Mercado Pago no está configurada. Agrega MERCADOPAGO_ACCESS_TOKEN para habilitar cobros reales."), 503

    pendiente_query = Pago.query.filter_by(usuario_id=current_user.id, tipo=tipo, estado="PENDIENTE")
    if tipo == "PREMIUM":
        pendiente_query = pendiente_query.filter_by(plan=plan)
    else:
        pendiente_query = pendiente_query.filter_by(contrato_id=contrato.id)
    pendiente = pendiente_query.order_by(Pago.created_at.desc()).first()
    if pendiente and pendiente.checkout_url:
        return jsonify(ok=True, checkout_url=pendiente.checkout_url)

    pago = Pago(
        usuario_id=current_user.id, contrato_id=contrato.id if contrato else None,
        tipo=tipo, plan=plan if tipo == "PREMIUM" else None,
        monto=monto, moneda="PEN", estado="PENDIENTE",
        external_reference="appmp-{}-{}".format(current_user.id, datetime.utcnow().strftime("%Y%m%d%H%M%S%f"))
    )
    db.session.add(pago)
    db.session.flush()
    base_url = request.url_root.rstrip("/")
    webhook = current_app.config.get("MERCADOPAGO_WEBHOOK_URL") or url_for("pagos.webhook", _external=True)
    preference = {
        "items": [{"title": descripcion, "quantity": 1, "currency_id": "PEN", "unit_price": float(monto)}],
        "payer": {"email": current_user.email},
        "external_reference": pago.external_reference,
        "notification_url": webhook,
        "back_urls": {
            "success": base_url + url_for("pagos.resultado", estado="success"),
            "failure": base_url + url_for("pagos.resultado", estado="failure"),
            "pending": base_url + url_for("pagos.resultado", estado="pending")
        },
        "auto_return": "approved"
    }
    try:
        result = _mercadopago_request("/checkout/preferences", preference, "POST")
        pago.preference_id = result.get("id")
        test_mode = str(current_app.config.get("MERCADOPAGO_ACCESS_TOKEN", "")).startswith("TEST-")
        pago.checkout_url = (result.get("sandbox_init_point") if test_mode else result.get("init_point")) or result.get("init_point")
        db.session.commit()
        return jsonify(ok=True, checkout_url=pago.checkout_url)
    except Exception as exc:
        db.session.rollback()
        current_app.logger.exception("No se pudo crear preferencia de pago")
        return jsonify(ok=False, message=str(exc)), 502


@pagos_bp.post("/webhook")
@csrf.exempt
def webhook():
    secret = current_app.config.get("MERCADOPAGO_WEBHOOK_SECRET")
    signature = request.headers.get("x-signature", "")
    request_id = request.headers.get("x-request-id", "")
    webhook_payload = request.get_json(silent=True) or {}
    webhook_data = webhook_payload.get("data") or {}
    data_id = (request.args.get("data.id") or webhook_data.get("id") or "").lower()
    parts = dict(item.split("=", 1) for item in signature.split(",") if "=" in item)
    ts, received = parts.get("ts"), parts.get("v1")
    if not secret or not ts or not received or not data_id:
        return jsonify(ok=False), 401
    manifest = "id:{};request-id:{};ts:{};".format(data_id, request_id, ts)
    expected = hmac.new(secret.encode(), manifest.encode(), hashlib.sha256).hexdigest()
    if not hmac.compare_digest(expected, received):
        return jsonify(ok=False), 401
    try:
        payment = _mercadopago_request("/v1/payments/" + data_id)
        external_reference = payment.get("external_reference")
        pago = Pago.query.filter_by(external_reference=external_reference).first()
        if not pago:
            return jsonify(ok=True), 200
        if Decimal(str(payment.get("transaction_amount") or 0)) != Decimal(pago.monto) or payment.get("currency_id") != pago.moneda:
            current_app.logger.warning("Importe o moneda distintos para pago %s", pago.id)
            return jsonify(ok=False), 400
        ya_aprobado = pago.estado == "APROBADO"
        pago.payment_id = str(payment.get("id"))
        status = payment.get("status")
        pago.estado = "APROBADO" if status == "approved" else ("RECHAZADO" if status in ("rejected", "cancelled") else "PENDIENTE")
        if pago.estado == "APROBADO" and not ya_aprobado and pago.tipo == "PREMIUM":
            perfil = PerfilProfesional.query.filter_by(usuario_id=pago.usuario_id).with_for_update().first()
            if perfil:
                base = max(datetime.utcnow(), perfil.premium_hasta or datetime.utcnow())
                perfil.premium_hasta = base + timedelta(days=30)
                perfil.plan_premium = pago.plan or "PROFESIONAL"
        elif pago.estado == "APROBADO" and not ya_aprobado and pago.tipo == "SERVICIO" and pago.contrato:
            pago.contrato.pagado = True
        db.session.commit()
        return jsonify(ok=True), 200
    except Exception:
        db.session.rollback()
        current_app.logger.exception("Error procesando webhook de Mercado Pago")
        return jsonify(ok=False), 500


@pagos_bp.get("/resultado/<estado>")
@login_required
def resultado(estado):
    mensajes = {
        "success": "El pago fue recibido por la pasarela. Estamos verificando su confirmación.",
        "pending": "El pago está pendiente de confirmación.",
        "failure": "El pago no fue aprobado. Puedes intentarlo nuevamente."
    }
    return render_template("pagos/resultado.html", mensaje=mensajes.get(estado, mensajes["pending"]))
