from typing import Optional
from datetime import datetime

from flask import Blueprint, current_app, flash, jsonify, redirect, render_template, request, url_for, session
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
    prestador_id: Optional[int] = Field(default=None, gt=0)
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
def nueva_demanda():
    categorias = Categoria.query.filter_by(activo=True).order_by(Categoria.nombre).all()
    servicios = Servicio.query.filter_by(activo=True).order_by(Servicio.nombre).all()
    if current_user.is_authenticated and not current_user.has_role("CLIENTE"):
        return redirect(url_for("index"))
    if request.method == "POST":
        if not current_user.is_authenticated:
            session["demanda_pendiente"] = {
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
                "prestador_id": request.form.get("prestador_id") or None,
            }
            return redirect(url_for("auth.login", next=url_for("demandas.confirmar_demanda")))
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
                "prestador_id": request.form.get("prestador_id") or None,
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
    categoria_inicial = request.args.get("categoria_id", type=int)
    if categoria_inicial and not any(c.id == categoria_inicial for c in categorias):
        categoria_inicial = None
    prestador_inicial = request.args.get("prestador_id", type=int)
    if prestador_inicial:
        perfil = PerfilProfesional.query.filter_by(id=prestador_inicial, estado="ACTIVO").first()
        if not perfil:
            prestador_inicial = None
    return render_template("demandas/nueva.html", categorias=categorias, servicios=servicios,
                           categoria_inicial=categoria_inicial, prestador_inicial=prestador_inicial)


@demandas_bp.post("/preparar")
def preparar_demanda():
    """Guarda temporalmente la solicitud del visitante hasta que inicie sesión."""
    payload = request.get_json(silent=True) or {}
    required = ("categoria_id", "titulo", "descripcion", "ciudad", "distrito")
    if any(not str(payload.get(key) or "").strip() for key in required):
        return jsonify(ok=False, message="Completa los datos obligatorios de tu solicitud."), 400
    session["demanda_pendiente"] = payload
    session.modified = True
    return jsonify(ok=True, login_url=url_for("auth.login", next=url_for("demandas.confirmar_demanda")))


@demandas_bp.route("/confirmar", methods=["GET", "POST"])
@login_required
@roles_required("CLIENTE")
def confirmar_demanda():
    datos = session.get("demanda_pendiente")
    if not datos:
        flash("No hay una solicitud pendiente por confirmar.", "warning")
        return redirect(url_for("demandas.nueva_demanda"))
    if request.method == "POST":
        try:
            resultado = DemandaService.crear_demanda(datos, cliente_id=current_user.id)
            session.pop("demanda_pendiente", None)
            flash("Solicitud publicada. Encontramos {} prestadores compatibles.".format(
                resultado["total_prestadores"]), "success")
            return redirect(url_for("demandas.ver_matches", demanda_id=resultado["demanda_id"]))
        except ValueError as exc:
            flash(str(exc), "warning")
        except Exception:
            current_app.logger.exception("Error al confirmar demanda pendiente")
            flash("No fue posible publicar la solicitud. Revisa los datos e inténtalo nuevamente.", "danger")
    return render_template("demandas/confirmar.html", datos=datos)


@demandas_bp.get("/mis-solicitudes")
@login_required
@roles_required("CLIENTE")
def mis_solicitudes():
    from sqlalchemy import func
    from datetime import timedelta
    resumen = (db.session.query(Matching.demanda_id, func.count(Matching.id).label("total"))
               .group_by(Matching.demanda_id).subquery())
    query = (db.session.query(Demanda, func.coalesce(resumen.c.total, 0).label("total_matches"))
             .outerjoin(resumen, resumen.c.demanda_id == Demanda.id)
             .filter(Demanda.cliente_id == current_user.id))
    categoria_id = request.args.get("categoria_id", type=int)
    fecha_desde, fecha_hasta = request.args.get("fecha_desde"), request.args.get("fecha_hasta")
    if categoria_id:
        query = query.filter(Demanda.categoria_id == categoria_id)
    try:
        if fecha_desde:
            query = query.filter(Demanda.created_at >= datetime.strptime(fecha_desde, "%Y-%m-%d"))
        if fecha_hasta:
            query = query.filter(Demanda.created_at < datetime.strptime(fecha_hasta, "%Y-%m-%d") + timedelta(days=1))
    except ValueError:
        flash("El rango de fechas no es válido.", "warning")
    filas = query.order_by(Demanda.created_at.desc()).all()
    categorias = Categoria.query.filter_by(activo=True).order_by(Categoria.nombre).all()
    return render_template("demandas/mis_solicitudes.html", solicitudes=filas, categorias=categorias,
                           filtros={"categoria_id": categoria_id or "", "fecha_desde": fecha_desde or "",
                                    "fecha_hasta": fecha_hasta or ""})


@demandas_bp.post("/<int:demanda_id>/actualizar")
@login_required
@roles_required("CLIENTE")
def actualizar_demanda_publicada(demanda_id):
    payload = request.get_json(silent=True) or {}
    try:
        resultado = DemandaService.actualizar_demanda_publicada(
            demanda_id, cliente_id=current_user.id, datos=payload
        )
        return jsonify(ok=True, message="Solicitud actualizada y coincidencias revisadas.", **resultado)
    except ValueError as exc:
        return jsonify(ok=False, message=str(exc)), 400
    except Exception:
        current_app.logger.exception("Error al actualizar demanda publicada %s", demanda_id)
        return jsonify(ok=False, message="No se pudo actualizar la solicitud."), 500


@demandas_bp.post("/<int:demanda_id>/cancelar")
@login_required
@roles_required("CLIENTE")
def cancelar_demanda(demanda_id):
    try:
        demanda = Demanda.query.filter_by(id=demanda_id, cliente_id=current_user.id).with_for_update().first()
        if not demanda:
            return jsonify(ok=False, message="No se encontró la demanda o no tienes permiso."), 404
        if demanda.estado not in ("PUBLICADA", "EN_MATCHING", "ASIGNADA", "EN_PROCESO"):
            return jsonify(ok=False, message="Esta solicitud ya está cerrada y no se puede cancelar."), 409

        payload = request.get_json(silent=True) or {}
        motivos_validos = {"Ya no necesito el servicio", "El proveedor no llegó", "No llegamos a un acuerdo", "Quiero reprogramarlo", "Otro motivo"}
        motivo = str(payload.get("motivo") or "").strip()
        detalle = str(payload.get("detalle") or "").strip()
        if motivo not in motivos_validos:
            return jsonify(ok=False, message="Selecciona un motivo válido para cancelar."), 400
        if motivo == "Otro motivo":
            if len(detalle) < 5:
                return jsonify(ok=False, message="Describe brevemente el motivo de la cancelación."), 400
            motivo = "Otro motivo: " + detalle
        aceptado = (Matching.query.filter_by(demanda_id=demanda.id, estado="ACEPTADO")
                    .with_for_update().first())

        # Si ya se confirmó un prestador, dejar constancia y avisarle antes de cerrar.
        if aceptado:
            perfil = db.session.get(PerfilProfesional, aceptado.perfil_id)
            if perfil:
                db.session.add(EventoDemanda(
                    demanda_id=demanda.id, matching_id=aceptado.id,
                    remitente_id=current_user.id, destinatario_id=perfil.usuario_id,
                    tipo="CANCELACION_CLIENTE",
                    mensaje="El cliente canceló la demanda. Motivo: {}".format(motivo)
                ))

        for match in Matching.query.filter_by(demanda_id=demanda.id).with_for_update().all():
            if match.estado == "ACEPTADO":
                match.estado = "RECHAZADO"
            elif match.estado not in ("RECHAZADO", "EXPIRADO"):
                match.estado = "RECHAZADO"
        from app.models import Contrato
        contrato = Contrato.query.filter_by(demanda_id=demanda.id).first()
        if contrato and not contrato.calificacion:
            contrato.estado = "CANCELADO"
            contrato.fecha_fin = datetime.utcnow()
        demanda.estado = "CANCELADA"
        db.session.commit()
        return jsonify(ok=True, message="Servicio cancelado correctamente. Se notificó al prestador confirmado." if aceptado else "Servicio cancelado correctamente.")
    except Exception:
        db.session.rollback()
        current_app.logger.exception("Error al cancelar demanda %s", demanda_id)
        return jsonify(ok=False, message="No fue posible cancelar la demanda. Inténtalo nuevamente."), 500


from functools import lru_cache


@lru_cache(maxsize=512)
def _embedding_catalogo(texto):
    from app.services.embedding_service import EmbeddingService
    return tuple(EmbeddingService.generar_embedding(texto))


@demandas_bp.post("/api/clasificar-necesidad")
def clasificar_necesidad():
    """Sugiere categoría/servicio solo si la confianza supera el umbral."""
    texto = (request.get_json(silent=True) or {}).get("texto", "").strip()
    try:
        from app.services.clasificador_service import ClasificadorService
        sugerencias = ClasificadorService.sugerir(texto, limite=1)
    except Exception:
        current_app.logger.exception("No se pudo clasificar la necesidad")
        sugerencias = []
    return jsonify(ok=True, sugerencia=sugerencias[0] if sugerencias else None)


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
        .filter(Matching.estado.notin_(["RECHAZADO", "EXPIRADO"]))
        .filter(Matching.estado == "ACEPTADO" if demanda.estado in ("ASIGNADA", "EN_PROCESO", "COMPLETADA") else True)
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
            "foto_url": perfil.foto_url,
            "ciudad": perfil.ciudad,
            "distrito": perfil.distrito,
            "puntuacion": float(perfil.puntuacion or 0),
            "trabajos_completados": perfil.trabajos_completados or 0,
            "score": float(match.score or 0),
            "distancia_km": float(match.distancia_km) if match.distancia_km is not None else None,
            "estado": match.estado,
            "no_leidos": EventoDemanda.query.filter_by(
                matching_id=match.id, destinatario_id=current_user.id, leido=False
            ).filter(EventoDemanda.tipo.in_(["MENSAJE", "CONSULTA"])).count(),
        })
    from app.models import Contrato, Calificacion
    contrato = Contrato.query.filter_by(demanda_id=demanda.id).first()
    calificacion = Calificacion.query.filter_by(contrato_id=contrato.id).first() if contrato else None
    return render_template("demandas/resultado.html", demanda=demanda, matches=candidatos,
                           calificacion=calificacion, contrato=contrato)


@demandas_bp.get("/mis-oportunidades")
@login_required
@roles_required("PRESTADOR")
def mis_oportunidades():
    from datetime import timedelta
    perfil = current_user.perfil_profesional
    if perfil is None:
        flash("Completa primero tu perfil profesional.", "warning")
        return redirect(url_for("auth.gestionar_roles"))
    query = (db.session.query(Matching, Demanda)
        .join(Demanda, Demanda.id == Matching.demanda_id)
        .filter(Matching.perfil_id == perfil.id,
            Demanda.estado.in_(["PUBLICADA", "EN_MATCHING", "ASIGNADA", "EN_PROCESO", "COMPLETADA", "CANCELADA"]),
            Matching.estado.in_(["PENDIENTE", "NOTIFICADO", "ACEPTADO", "RECHAZADO", "EXPIRADO"])))
    categoria_id = request.args.get("categoria_id", type=int)
    fecha_desde, fecha_hasta = request.args.get("fecha_desde"), request.args.get("fecha_hasta")
    if categoria_id:
        query = query.filter(Demanda.categoria_id == categoria_id)
    try:
        if fecha_desde:
            query = query.filter(Demanda.created_at >= datetime.strptime(fecha_desde, "%Y-%m-%d"))
        if fecha_hasta:
            query = query.filter(Demanda.created_at < datetime.strptime(fecha_hasta, "%Y-%m-%d") + timedelta(days=1))
    except ValueError:
        flash("El rango de fechas no es válido.", "warning")
    filas = query.order_by(Demanda.created_at.desc(), Matching.created_at.desc()).all()
    items = []
    for match, demanda in filas:
        telefono = demanda.cliente.telefono or ""
        digitos = "".join(ch for ch in telefono if ch.isdigit())
        whatsapp = ("51" + digitos) if len(digitos) == 9 else digitos
        no_leidos = EventoDemanda.query.filter_by(
            matching_id=match.id, destinatario_id=current_user.id, leido=False
        ).filter(EventoDemanda.tipo.in_(["MENSAJE", "CONSULTA"])).count()
        items.append({"match": match, "demanda": demanda, "telefono_whatsapp": whatsapp,
                      "no_leidos": no_leidos})
    categorias = Categoria.query.filter_by(activo=True).order_by(Categoria.nombre).all()
    return render_template("demandas/oportunidades.html", items=items, categorias=categorias,
                           destacado_id=request.args.get("matching_id", type=int),
                           abrir_chat=request.args.get("abrir_chat") == "1",
                           filtros={"categoria_id": categoria_id or "", "fecha_desde": fecha_desde or "",
                                    "fecha_hasta": fecha_hasta or ""})

