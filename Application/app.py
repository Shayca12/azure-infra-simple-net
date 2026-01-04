from flask import Flask, request, jsonify
import os
import psycopg2

app = Flask(__name__)

def get_conn():
    return psycopg2.connect(
        host=os.getenv("DB_HOST"),
        dbname=os.getenv("DB_NAME"),
        user=os.getenv("DB_USER"),
        password=os.getenv("DB_PASS"),
    )

@app.get("/data")
def data():
    # חובה לקבל את שלושת הפרמטרים ב-GET
    name = request.args.get("name")
    value = request.args.get("value")
    time = request.args.get("time")

    if not name or not value or not time:
        return jsonify({
            "error": "Missing required query params: name, value, time"
        }), 400

    # המרה למספר (אם value לא מספר -> 400)
    try:
        value_num = float(value)
    except ValueError:
        return jsonify({"error": "value must be a number"}), 400

    # שמירה ל-PostgreSQL
    conn = get_conn()
    cur = conn.cursor()

    # טבלה נוצרת אם לא קיימת
    cur.execute("""
        CREATE TABLE IF NOT EXISTS measurements (
          id SERIAL PRIMARY KEY,
          name TEXT NOT NULL,
          value DOUBLE PRECISION NOT NULL,
          time TEXT NOT NULL
        );
    """)

    cur.execute(
        "INSERT INTO measurements (name, value, time) VALUES (%s, %s, %s)",
        (name, value_num, time)
    )

    conn.commit()
    cur.close()
    conn.close()

    # מחזיר את אותו JSON
    return jsonify({
        "name": name,
        "value": value_num,
        "time": time
    })

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
