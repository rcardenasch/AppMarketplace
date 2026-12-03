import re
import unicodedata
from functools import lru_cache

from app.models import Categoria, Servicio
from app.services.embedding_service import EmbeddingService


STOPWORDS = {
    "necesito", "quiero", "quisiera", "busco", "requiero", "solicito",
    "para", "con", "una", "uno", "unos", "unas", "el", "la", "los",
    "las", "de", "del", "en", "por", "mi", "me", "que", "se", "un",
    "al", "y", "o", "a", "es", "tengo", "hacer", "favor", "ayuda",
    "servicio", "alguien", "puede", "podria", "puedan", "hola", "trabajo"
}


def _normalizar(valor):
    valor = unicodedata.normalize("NFKD", valor or "").encode("ascii", "ignore").decode().lower()
    return set(re.findall(r"[a-z0-9]+", valor)) - STOPWORDS


@lru_cache(maxsize=2048)
def _embedding_catalogo(texto):
    return tuple(EmbeddingService.generar_embedding(texto))


class ClasificadorService:
    UMBRAL = 0.43
    MARGEN = 0.025

    @classmethod
    def sugerir(cls, texto, limite=8):
        texto = (texto or "").strip()
        palabras = _normalizar(texto)
        if len(texto) < 12 or len(palabras) < 2:
            return []

        vector = EmbeddingService.generar_embedding(texto)
        resultados = []
        for categoria in Categoria.query.filter_by(activo=True).all():
            servicios = Servicio.query.filter_by(categoria_id=categoria.id, activo=True).all()
            opciones = [(None, categoria.nombre, categoria.descripcion or "")] + [
                (s, s.nombre, s.descripcion or "") for s in servicios
            ]
            for servicio, nombre, descripcion in opciones:
                catalogo = f"{categoria.nombre}. {nombre}. {descripcion}".strip()
                etiquetas = _normalizar(catalogo)
                lexical = len(palabras & etiquetas) / max(1, len(palabras))
                vector_catalogo = _embedding_catalogo(catalogo)
                semantic = sum(float(a) * float(b) for a, b in zip(vector, vector_catalogo))
                score = max(0.0, min(1.0, semantic * .82 + lexical * .18))
                resultados.append({
                    "score": score, "lexical": lexical, "categoria": categoria,
                    "servicio": servicio
                })

        resultados.sort(key=lambda x: x["score"], reverse=True)
        if not resultados:
            return []
        top = resultados[0]
        second = resultados[1]["score"] if len(resultados) > 1 else 0.0
        if top["score"] < cls.UMBRAL or not (top["lexical"] >= .20 or top["score"] - second >= cls.MARGEN):
            return []

        # Retorna alternativas con score suficiente; evita categorías duplicadas
        # cuando el prestador está describiendo una misma especialidad.
        salida, vistos = [], set()
        for item in resultados:
            if item["score"] < cls.UMBRAL - .04:
                continue
            categoria, servicio = item["categoria"], item["servicio"]
            key = (categoria.id, servicio.id if servicio else None)
            if key in vistos:
                continue
            vistos.add(key)
            salida.append({
                "categoria_id": categoria.id, "categoria": categoria.nombre,
                "servicio_id": servicio.id if servicio else None,
                "servicio": servicio.nombre if servicio else None,
                "confianza": round(float(item["score"]), 3)
            })
            if len(salida) >= max(1, min(20, int(limite))):
                break
        return salida
