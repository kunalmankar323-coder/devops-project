import os
from flask import Flask, jsonify
app = Flask(__name__)
NAME = os.getenv("APP_NAME", "MyApp")
ENV = os.getenv("APP_ENV", "dev")

@app.route("/")
def home():
    return f"<h1>{NAME}</h1><p>Environment: {ENV}</p>"

@app.route("/health")
def health():
    return jsonify(status="ok"), 200
