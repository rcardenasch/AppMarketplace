from datetime import datetime
from app.extensions.database import db

ID_TYPE = db.BigInteger().with_variant(db.Integer, "sqlite")


class Pago(db.Model):
    __tablename__ = "pagos"
    id = db.Column(ID_TYPE, primary_key=True)
    usuario_id = db.Column(ID_TYPE, db.ForeignKey("usuarios.id"), nullable=False, index=True)
    contrato_id = db.Column(ID_TYPE, db.ForeignKey("contratos.id"), nullable=True, index=True)
    tipo = db.Column(db.String(30), nullable=False, index=True)  # SERVICIO / PREMIUM
    plan = db.Column(db.String(20), nullable=True)
    monto = db.Column(db.Numeric(12, 2), nullable=False)
    moneda = db.Column(db.String(3), nullable=False, default="PEN")
    estado = db.Column(db.String(20), nullable=False, default="PENDIENTE", index=True)
    external_reference = db.Column(db.String(80), nullable=False, unique=True, index=True)
    preference_id = db.Column(db.String(100))
    payment_id = db.Column(db.String(100), unique=True)
    checkout_url = db.Column(db.Text)
    created_at = db.Column(db.DateTime, nullable=False, default=datetime.utcnow)
    updated_at = db.Column(db.DateTime, nullable=False, default=datetime.utcnow, onupdate=datetime.utcnow)
    usuario = db.relationship("Usuario")
    contrato = db.relationship("Contrato")
