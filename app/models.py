# app/models.py
from sqlalchemy import Column, Integer, String, Date, DateTime, Enum, Text, ForeignKey
from sqlalchemy.orm import relationship
from .database import Base
import enum
from datetime import datetime

class GenderEnum(enum.Enum):
    Male = "Male"
    Female = "Female"
    Other = "Other"

class Patient(Base):
    __tablename__ = "patients"

    patient_id = Column(Integer, primary_key=True, index=True)
    first_name = Column(String(100), nullable=False)
    last_name = Column(String(100), nullable=False)
    gender = Column(Enum(GenderEnum), default=GenderEnum.Other)
    date_of_birth = Column(Date, nullable=True)
    phone = Column(String(30))
    email = Column(String(255), unique=True)
    address = Column(Text)

    appointments = relationship("Appointment", back_populates="patient", cascade="all, delete-orphan")

class AppointmentStatusEnum(enum.Enum):
    Scheduled = "Scheduled"
    Completed = "Completed"
    Cancelled = "Cancelled"
    NoShow = "No-Show"

class Appointment(Base):
    __tablename__ = "appointments"

    appointment_id = Column(Integer, primary_key=True, index=True)
    patient_id = Column(Integer, ForeignKey("patients.patient_id"), nullable=False)
    doctor_id = Column(Integer, nullable=False)  # can relate to doctors table; kept simple for CRUD focus
    service_id = Column(Integer, nullable=False)
    room_id = Column(Integer, nullable=True)
    appointment_start = Column(DateTime, nullable=False)
    appointment_end = Column(DateTime, nullable=True)
    status = Column(Enum(AppointmentStatusEnum), default=AppointmentStatusEnum.Scheduled)
    notes = Column(Text)

    patient = relationship("Patient", back_populates="appointments")
