from datetime import datetime
from app.extensions.database import db

ID_TYPE = db.BigInteger().with_variant(db.Integer, "sqlite")


class EventoDemanda(db.Model):
    """Mensajes y avisos asociados a una solicitud."""
    __tablename__ = "eventos_demanda"

    id = db.Column(ID_TYPE, primary_key=True)
    demanda_id = db.Column(ID_TYPE, db.ForeignKey("demandas.id", ondelete="CASCADE"), nullable=False, index=True)
    matching_id = db.Column(ID_TYPE, db.ForeignKey("matches.id", ondelete="SET NULL"), nullable=True, index=True)
    remitente_id = db.Column(ID_TYPE, db.ForeignKey("usuarios.id"), nullable=False, index=True)
    destinatario_id = db.Column(ID_TYPE, db.ForeignKey("usuarios.id"), nullable=False, index=True)
    tipo = db.Column(db.String(30), nullable=False, default="MENSAJE")
    mensaje = db.Column(db.Text, nullable=False, default="")
    archivo_path = db.Column(db.String(500))
    archivo_nombre = db.Column(db.String(255))
    archivo_mime = db.Column(db.String(120))
    archivo_size = db.Column(db.Integer)
    leido = db.Column(db.Boolean, nullable=False, default=False, index=True)
    created_at = db.Column(db.DateTime, nullable=False, default=datetime.utcnow, index=True)

    demanda = db.relationship("Demanda", backref=db.backref("eventos", lazy="dynamic", cascade="all, delete-orphan"))
    matching = db.relationship("Matching")
    remitente = db.relationship("Usuario", foreign_keys=[remitente_id])
    destinatario = db.relationship("Usuario", foreign_keys=[destinatario_id])
