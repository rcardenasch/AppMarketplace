from app.extensions.database import db
from pgvector.sqlalchemy import Vector

ID_TYPE = db.BigInteger().with_variant(db.Integer, "sqlite")


class Demanda(db.Model):
    __tablename__ = "demandas"

    id = db.Column(ID_TYPE, primary_key=True)
    cliente_id = db.Column(ID_TYPE, db.ForeignKey("usuarios.id"), nullable=False, index=True)
    categoria_id = db.Column(ID_TYPE, db.ForeignKey("categorias.id"), nullable=False, index=True)
    servicio_id = db.Column(ID_TYPE, db.ForeignKey("servicios.id"), nullable=True, index=True)
    titulo = db.Column(db.String(200), nullable=False)
    descripcion = db.Column(db.Text, nullable=False)
    embedding = db.Column(Vector(384))
    departamento = db.Column(db.String(100))
    provincia = db.Column(db.String(100))
    ciudad = db.Column(db.String(100), nullable=False)
    distrito = db.Column(db.String(100), nullable=False)
    direccion = db.Column(db.String(250))
    referencia = db.Column(db.String(250))
    latitud = db.Column(db.Numeric(10, 7))
    longitud = db.Column(db.Numeric(10, 7))
    presupuesto = db.Column(db.Numeric(12, 2))
    estado = db.Column(db.String(25), nullable=False, default="PUBLICADA", index=True)
    created_at = db.Column(db.DateTime, server_default=db.func.now())

    cliente = db.relationship("Usuario", backref=db.backref("demandas", lazy="dynamic"))
    categoria = db.relationship("Categoria")
    servicio = db.relationship("Servicio")

    __table_args__ = (
        db.CheckConstraint(
            "estado IN ('BORRADOR','PUBLICADA','EN_MATCHING','ASIGNADA','EN_PROCESO','COMPLETADA','CANCELADA')",
            name="ck_demandas_estado_valido",
        ),
    )
