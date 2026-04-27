from datetime import datetime, timezone
import os
import socket
import time

from flask import Flask, jsonify

app = Flask(__name__)
started_at = time.time()


@app.get("/api/health")
def health():
    return jsonify({"status": "ok"}), 200


@app.get("/api/info")
def info():
    return (
        jsonify(
            {
                "service": "backend",
                "version": os.getenv("APP_VERSION", "dev"),
                "environment": os.getenv("APP_ENV", "local"),
                "hostname": socket.gethostname(),
                "utc_time": datetime.now(timezone.utc).isoformat(),
                "uptime_seconds": round(time.time() - started_at, 2),
            }
        ),
        200,
    )


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)

