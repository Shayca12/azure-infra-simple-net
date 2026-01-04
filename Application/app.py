from flask import Flask, request, jsonify
import os
import psycopg2
from datetime import datetime, timezone

app = Flask(__name__)

def get_conn():
    return psycopg2.connect(
        host=os.getenv("DB_HOST"),
        dbname=os.getenv("DB_NAME"),
        user=os.getenv("DB_USER"),
        password=os.getenv("DB_PASS"),
        connect_timeout=5
    )

@app.get("/health")
def health():
    return {"status": "ok"}

@app.post("/data")
def add_data():
    payload = request.get_json(force=True)

    name = payload.get("name")
    value = payload.get("value")

    if not name or value is None:
        return jsonify({"error": "Missing required fields: name, value"}), 400

    try:
        value_num = float(value)
    except (TypeError, ValueError):
        return jsonify({"error": "value must be a number"}), 400

    # Server-side exact timestamp (UTC)
    created_at = datetime.now(timezone.utc).isoformat()

    conn = get_conn()
    cur = conn.cursor()

    cur.execute("""
        CREATE TABLE IF NOT EXISTS measurements (
          id SERIAL PRIMARY KEY,
          name TEXT NOT NULL,
          value DOUBLE PRECISION NOT NULL,
          created_at TIMESTAMPTZ NOT NULL
        );
    """)

    cur.execute(
        "INSERT INTO measurements (name, value, created_at) VALUES (%s, %s, %s)",
        (name, value_num, created_at)
    )

    conn.commit()
    cur.close()
    conn.close()

    return jsonify({
        "name": name,
        "value": value_num,
        "created_at": created_at
    }), 201

@app.get("/data")
def read_data():
    conn = get_conn()
    cur = conn.cursor()

    cur.execute("""
        SELECT id, name, value, created_at
        FROM measurements
        ORDER BY id DESC
        LIMIT 20
    """)

    rows = cur.fetchall()
    cur.close()
    conn.close()

    return jsonify([
        {
            "id": r[0],
            "name": r[1],
            "value": float(r[2]),
            "created_at": r[3].isoformat()
        }
        for r in rows
    ])

if __name__ == "__main__":
    port = int(os.environ.get("APP_PORT", "5000"))
    app.run(host="0.0.0.0", port=port)
