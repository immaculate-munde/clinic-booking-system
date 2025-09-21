# Clinic Booking CRUD (FastAPI)

## Overview
Simple FastAPI CRUD app for Patients and Appointments using MySQL (clinic_db schema).

## Requirements
- Python 3.8+
- MySQL (create `clinic_db` using provided SQL schema or run schema file)

## Setup
1. Create the MySQL schema using the provided `clinic_db_schema.sql`:
   mysql -u your_user -p < clinic_db_schema.sql

Create a virtual env and install dependencies:
python -m venv venv
source venv/bin/activate   # or venv\\Scripts\\activate on Windows
pip install -r requirements.txt

Create a .env file in project root (example provided) and set your DB credentials.

Run the app:
uvicorn app.main:app --reload

API docs:
Open http://127.0.0.1:8000/docs for interactive docs (Swagger UI).