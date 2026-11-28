"""Módulo de conexión a PostgreSQL mediante SQLAlchemy y variables de entorno."""
import os
from dotenv import load_dotenv
from sqlalchemy import create_engine
from sqlalchemy.engine import Engine

# Carga las variables del archivo .env si está presente
load_dotenv()


def get_engine() -> Engine:
    """Crea y retorna un engine de SQLAlchemy conectado a PostgreSQL."""
    pg_host = os.getenv("PG_HOST", "localhost")
    pg_port = os.getenv("PG_PORT", "5432")
    pg_db = os.getenv("PG_DB", "olist_analytics")
    pg_user = os.getenv("PG_USER", "postgres")
    pg_password = os.getenv("PG_PASSWORD")

    if not pg_password:
        raise ValueError(
            "Falta PG_PASSWORD en el archivo .env o en las variables de entorno."
        )

    connection_url = (
        f"postgresql+psycopg2://{pg_user}:{pg_password}@{pg_host}:{pg_port}/{pg_db}"
    )
    return create_engine(connection_url)