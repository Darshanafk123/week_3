# models.py
from flask_sqlalchemy import SQLAlchemy
from datetime import datetime

db = SQLAlchemy()


class Users(db.Model):
    __tablename__ = "users"
    id = db.Column(db.Integer, primary_key=True)
    username = db.Column(db.String, nullable=False)
    email = db.Column(db.String, unique=True, nullable=False)
    phone = db.Column(db.String)
    password = db.Column(db.String, nullable=False)


class Internships(db.Model):
    __tablename__ = "internships"
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String)
    domains = db.Column(db.String)
    skills = db.Column(db.String)
    paid = db.Column(db.String)
    duration = db.Column(db.String)
    role = db.Column(db.String)
    location = db.Column(db.String)
    mode = db.Column(db.String)
    prerequisites = db.Column(db.String)
    stipend = db.Column(db.String)
    other = db.Column(db.String)


class Applications(db.Model):
    __tablename__ = "applications"
    id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    user_id = db.Column(db.Integer, nullable=False)
    internship_id = db.Column(db.Integer, nullable=False)

    name = db.Column(db.String, nullable=False)
    email = db.Column(db.String, nullable=False)
    phone = db.Column(db.String, nullable=False)
    location = db.Column(db.String, nullable=False)
    experience = db.Column(db.String)
    portfolio = db.Column(db.String)

    applied_at = db.Column(db.String, default=lambda: datetime.now().isoformat())
