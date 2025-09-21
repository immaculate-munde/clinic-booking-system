# app/schemas.py
from pydantic import BaseModel, EmailStr
from typing import Optional
from datetime import date, datetime
from enum import Enum

class Gender(str, Enum):
    Male = "Male"
    Female = "Female"
    Other = "Other"

class PatientBase(BaseModel):
    first_name: str
    last_name: str
    gender: Optional[Gender] = Gender.Other
    date_of_birth: Optional[date] = None
    phone: Optional[str] = None
    email: Optional[EmailStr] = None
    address: Optional[str] = None

class PatientCreate(PatientBase):
    pass

class PatientUpdate(BaseModel):
    first_name: Optional[str]
    last_name: Optional[str]
    gender: Optional[Gender]
    date_of_birth: Optional[date]
    phone: Optional[str]
    email: Optional[EmailStr]
    address: Optional[str]

class PatientOut(PatientBase):
    patient_id: int
    class Config:
        orm_mode = True

class AppointmentBase(BaseModel):
    patient_id: int
    doctor_id: int
    service_id: int
    room_id: Optional[int] = None
    appointment_start: datetime
    appointment_end: Optional[datetime] = None
    status: Optional[str] = "Scheduled"
    notes: Optional[str] = None

class AppointmentCreate(AppointmentBase):
    pass

class AppointmentUpdate(BaseModel):
    doctor_id: Optional[int]
    service_id: Optional[int]
    room_id: Optional[int]
    appointment_start: Optional[datetime]
    appointment_end: Optional[datetime]
    status: Optional[str]
    notes: Optional[str]

class AppointmentOut(AppointmentBase):
    appointment_id: int
    class Config:
        orm_mode = True
