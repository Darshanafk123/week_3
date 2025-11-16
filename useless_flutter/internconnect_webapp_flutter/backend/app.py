# app.py
import os
from flask import Flask, request, jsonify
from flask_cors import CORS
from sqlalchemy import func, or_
from datetime import datetime

# import models (uses the db object defined there)
from models import db, Users, Internships, Applications

app = Flask(__name__)
CORS(app)

# ---------------------------
# FORCE DATABASE PATH TO backend/database.db
# ---------------------------
BASE_DIR = os.path.dirname(os.path.abspath(__file__))  # backend/
DB_PATH = os.path.join(BASE_DIR, "database.db")
print("Using database:", DB_PATH)

app.config["SQLALCHEMY_DATABASE_URI"] = f"sqlite:///{DB_PATH}"
app.config["SQLALCHEMY_TRACK_MODIFICATIONS"] = False

db.init_app(app)

# IMPORTANT: do not blindly recreate tables if you have a populated DB.
# We still call create_all() inside app context to ensure models exist when needed,
# but it won't overwrite existing data. If you prefer, you can remove the block.
with app.app_context():
    db.create_all()


# ---------------------------
# Helpers
# ---------------------------
def internship_to_dict(i: Internships):
    return {
        "id": i.id,
        "name": getattr(i, "name", None) or getattr(i, "company", None) or "",
        "domains": i.domains,
        "skills": i.skills,
        "paid": i.paid,
        "duration": i.duration,
        "role": i.role,
        "location": i.location,
        "mode": i.mode,
        "prerequisites": i.prerequisites,
        "stipend": i.stipend,
        "other": i.other,
    }


# ---------------------------
# Auth: Register
# ---------------------------
@app.route("/register", methods=["POST"])
def register():
    data = request.get_json(silent=True) or {}

    username = (data.get("username") or "").strip()
    email = (data.get("email") or "").strip().lower()
    phone = data.get("phone")
    password = (data.get("password") or "").strip()

    if not username or not email or not password:
        return jsonify({"success": False, "message": "username, email & password required"}), 400

    if Users.query.filter_by(email=email).first():
        return jsonify({"success": False, "message": "Email already exists"}), 200

    user = Users(username=username, email=email, phone=phone, password=password)
    db.session.add(user)
    db.session.commit()

    return jsonify({"success": True, "message": "User registered successfully"}), 200


# ---------------------------
# Auth: Login
# ---------------------------
@app.route("/login", methods=["POST"])
def login():
    data = request.get_json(silent=True) or {}

    email = (data.get("email") or "").strip().lower()
    password = (data.get("password") or "").strip()

    if not email or not password:
        return jsonify({"success": False, "message": "email and password required"}), 400

    user = Users.query.filter_by(email=email).first()

    if not user or user.password != password:
        return jsonify({"success": False, "message": "Invalid credentials"}), 200

    # Return user object to match Flutter expectations
    return jsonify({
        "success": True,
        "message": "Login successful",
        "user": {
            "id": user.id,
            "username": user.username,
            "email": user.email
        }
    }), 200


# ---------------------------
# Get all internships (used by UI)
# ---------------------------
@app.route("/internships", methods=["GET"])
def get_internships():
    internships = Internships.query.all()
    data = [internship_to_dict(i) for i in internships]
    return jsonify({"success": True, "count": len(data), "results": data}), 200


# ---------------------------
# Get internship by id
# ---------------------------
@app.route("/internships/<int:internship_id>", methods=["GET"])
def internship_by_id(internship_id):
    i = Internships.query.get(internship_id)
    if not i:
        return jsonify({"success": False, "message": "Internship not found"}), 404
    return jsonify({"success": True, "internship": internship_to_dict(i)}), 200


# ---------------------------
# Search internships (OR logic for skills/domains, case-insensitive)
# ---------------------------
@app.route("/internships/search", methods=["POST"])
def internship_search():
    filters = request.get_json(silent=True) or {}

    domain_filters = filters.get("domain")
    skill_filters = filters.get("skill")
    location = filters.get("location")
    mode = filters.get("mode")
    paid = filters.get("paid")

    page = int(filters.get("page", 1))
    page_size = int(filters.get("page_size", 20))
    offset = (page - 1) * page_size

    query = Internships.query

    # DOMAIN (OR)
    if domain_filters:
        if isinstance(domain_filters, list):
            domain_conditions = [
                func.lower(Internships.domains).like(f"%{str(d).strip().lower()}%")
                for d in domain_filters if d
            ]
            if domain_conditions:
                query = query.filter(or_(*domain_conditions))
        else:
            query = query.filter(func.lower(Internships.domains).like(f"%{str(domain_filters).strip().lower()}%"))

    # SKILLS (OR)
    if skill_filters:
        if isinstance(skill_filters, list):
            skill_conditions = [
                func.lower(Internships.skills).like(f"%{str(s).strip().lower()}%")
                for s in skill_filters if s
            ]
            if skill_conditions:
                query = query.filter(or_(*skill_conditions))
        else:
            query = query.filter(func.lower(Internships.skills).like(f"%{str(skill_filters).strip().lower()}%"))

    # LOCATION (AND)
    if location:
        query = query.filter(func.lower(Internships.location).like(f"%{str(location).strip().lower()}%"))

    # MODE (AND)
    if mode:
        query = query.filter(func.lower(Internships.mode).like(f"%{str(mode).strip().lower()}%"))

    # PAID (AND)
    if paid:
        query = query.filter(func.lower(Internships.paid).like(f"%{str(paid).strip().lower()}%"))

    total = query.count()
    rows = query.offset(offset).limit(page_size).all()
    results = [internship_to_dict(r) for r in rows]

    return jsonify({"success": True, "count": total, "results": results}), 200


# ---------------------------
# Apply
# ---------------------------
@app.route("/apply", methods=["POST"])
def apply():
    data = request.get_json(silent=True) or {}

    required = ["user_id", "internship_id", "name", "email", "phone", "location"]
    for f in required:
        if not data.get(f):
            return jsonify({"success": False, "message": f"{f} is required"}), 400

    application = Applications(
        user_id=int(data["user_id"]),
        internship_id=int(data["internship_id"]),
        name=data["name"],
        email=data["email"],
        phone=data["phone"],
        location=data["location"],
        experience=data.get("experience", ""),
        portfolio=data.get("portfolio", ""),
        applied_at=datetime.now().isoformat()
    )

    db.session.add(application)
    db.session.commit()

    return jsonify({"success": True, "message": "Application submitted"}), 200


# ---------------------------
# Get user applications
# ---------------------------
@app.route("/applications/<int:user_id>", methods=["GET"])
def get_user_applications(user_id):
    apps = Applications.query.filter_by(user_id=user_id).all()
    output = []
    for a in apps:
        internship = Internships.query.get(a.internship_id)
        output.append({
            "application_id": a.id,
            "internship_id": a.internship_id,
            "internship_name": internship.name if internship else "Unknown",
            "role": internship.role if internship else "",
            "applied_at": a.applied_at,
        })
    return jsonify({"success": True, "results": output}), 200


# ---------------------------
# Run
# ---------------------------
if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)
