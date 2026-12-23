from datetime import datetime
from app.extensions.database import db

ID_TYPE = db.BigInteger().with_variant(db.Integer, "sqlite")

class Contrato(db.Model):
    __tablename__ = "contratos"
    id = db.Column(ID_TYPE, primary_key=True)
    demanda_id = db.Column(ID_TYPE, db.ForeignKey("demandas.id"), nullable=False, index=True)
    prestador_id = db.Column(ID_TYPE, db.ForeignKey("usuarios.id"), nullable=False, index=True)
    monto = db.Column(db.Numeric(12, 2), nullable=False, default=0)
    pagado = db.Column(db.Boolean, nullable=False, default=False, server_default=db.false())
    estado = db.Column(db.String(20), nullable=False, default="PENDIENTE", index=True)
    fecha_inicio = db.Column(db.DateTime)
    fecha_fin = db.Column(db.DateTime)
    created_at = db.Column(db.DateTime, nullable=False, default=datetime.utcnow)
    demanda = db.relationship("Demanda", backref=db.backref("contrato", uselist=False))
    prestador = db.relationship("Usuario", foreign_keys=[prestador_id])
    calificacion = db.relationship("Calificacion", back_populates="contrato", uselist=False)

    __table_args__ = (
        db.CheckConstraint(
            "estado IN ('PENDIENTE','ACEPTADO','EN_PROCESO','COMPLETADO','CANCELADO')",
            name="ck_contratos_estado_valido",
        ),
    )
