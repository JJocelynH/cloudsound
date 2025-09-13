import psycopg2
from psycopg2.extras import RealDictCursor

def get_db_connection():
    return psycopg2.connect(
        dbname="cloud-backend",
        user="swen610",
        password="qwerty123",
        host="localhost",
        port="5432"
    )

def execute_get_one(query, params=None):
    with get_db_connection() as conn:
        with conn.cursor(cursor_factory=RealDictCursor) as cur:
            cur.execute(query, params or ())
            return cur.fetchone()

def execute_get_all(query, params=None):
    with get_db_connection() as conn:
        with conn.cursor(cursor_factory=RealDictCursor) as cur:
            cur.execute(query, params or ())
            return cur.fetchall()

def execute_commit(query, params=None):
    with get_db_connection() as conn:
        with conn.cursor() as cur:
            cur.execute(query, params or ())
            conn.commit()

def execute_schema(path):
    with open(path, "r") as file:
        queries = file.read()

    with get_db_connection() as conn:
        with conn.cursor() as cur:
            cur.execute(queries)
            conn.commit()
    
