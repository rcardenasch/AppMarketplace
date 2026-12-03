from app.extensions.database import db

ID_TYPE = db.BigInteger().with_variant(db.Integer, "sqlite")


class PerfilServicio(db.Model):
    __tablename__ = "perfil_servicios"
    id = db.Column(ID_TYPE, primary_key=True)
    perfil_id = db.Column(ID_TYPE, db.ForeignKey("perfil_profesional.id", ondelete="CASCADE"), nullable=False)
    servicio_id = db.Column(ID_TYPE, db.ForeignKey("servicios.id"), nullable=False)
    __table_args__ = (db.UniqueConstraint("perfil_id", "servicio_id", name="uq_perfil_servicio"),)
    servicio = db.relationship("Servicio")
