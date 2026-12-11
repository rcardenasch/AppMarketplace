from datetime import datetime
from app.extensions.database import db

ID_TYPE = db.BigInteger().with_variant(db.Integer, "sqlite")

class Calificacion(db.Model):
    __tablename__ = "calificaciones"
    id = db.Column(ID_TYPE, primary_key=True)
    contrato_id = db.Column(ID_TYPE, db.ForeignKey("contratos.id"), nullable=False, unique=True, index=True)
    cliente_id = db.Column(ID_TYPE, db.ForeignKey("usuarios.id"), nullable=False, index=True)
    prestador_id = db.Column(ID_TYPE, db.ForeignKey("usuarios.id"), nullable=False, index=True)
    estrellas = db.Column(db.Integer, nullable=False)
    comentario = db.Column(db.Text)
    hitos = db.Column(db.JSON, nullable=False, default=dict)
    created_at = db.Column(db.DateTime, nullable=False, default=datetime.utcnow)
    contrato = db.relationship("Contrato", back_populates="calificacion")
    cliente = db.relationship("Usuario", foreign_keys=[cliente_id])
    prestador = db.relationship("Usuario", foreign_keys=[prestador_id])
