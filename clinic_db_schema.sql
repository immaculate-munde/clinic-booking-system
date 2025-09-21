-- clinic_db_schema.sql
-- Clinic Booking System schema for MySQL (compatible with MySQL 5.7+ and 8.x)
-- Drop existing objects if present (safe to re-run)
DROP DATABASE IF EXISTS clinic_db;
CREATE DATABASE clinic_db CHARACTER SET = 'utf8mb4' COLLATE = 'utf8mb4_unicode_ci';
USE clinic_db;

-- Patients table
CREATE TABLE patients (
    patient_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    gender ENUM('Male','Female','Other') DEFAULT 'Other',
    date_of_birth DATE,
    phone VARCHAR(30),
    email VARCHAR(255),
    address TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_patient_email (email)
) ENGINE=InnoDB;

-- Doctors table
CREATE TABLE doctors (
    doctor_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    specialty VARCHAR(150),
    phone VARCHAR(30),
    email VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_doctor_email (email)
) ENGINE=InnoDB;

-- Services offered by clinic (e.g., Consultation, X-Ray)
CREATE TABLE services (
    service_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    description TEXT,
    base_fee DECIMAL(10,2) DEFAULT 0.00,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_service_name (name)
) ENGINE=InnoDB;

-- Many-to-Many: doctors <-> services (which services a doctor provides)
CREATE TABLE doctor_services (
    doctor_id INT NOT NULL,
    service_id INT NOT NULL,
    fee_override DECIMAL(10,2) DEFAULT NULL, -- if doctor charges different fee
    PRIMARY KEY (doctor_id, service_id),
    CONSTRAINT fk_ds_doctor FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_ds_service FOREIGN KEY (service_id) REFERENCES services(service_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Rooms (optional): for in-person appointments
CREATE TABLE rooms (
    room_id INT AUTO_INCREMENT PRIMARY KEY,
    room_name VARCHAR(100) NOT NULL UNIQUE,
    floor VARCHAR(20),
    notes TEXT
) ENGINE=InnoDB;

-- Appointments table (One patient can have many appointments; one doctor many appointments)
CREATE TABLE appointments (
    appointment_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    service_id INT NOT NULL,
    room_id INT DEFAULT NULL,
    appointment_start DATETIME NOT NULL,
    appointment_end DATETIME DEFAULT NULL,
    status ENUM('Scheduled','Completed','Cancelled','No-Show') DEFAULT 'Scheduled',
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_appt_patient FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_appt_doctor FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_appt_service FOREIGN KEY (service_id) REFERENCES services(service_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_appt_room FOREIGN KEY (room_id) REFERENCES rooms(room_id) ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_appt_patient (patient_id),
    INDEX idx_appt_doctor (doctor_id),
    INDEX idx_appt_start (appointment_start)
) ENGINE=InnoDB;

-- Prescriptions (one-to-many with appointments)
CREATE TABLE prescriptions (
    prescription_id INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id INT NOT NULL,
    issued_by_doctor_id INT NOT NULL,
    issued_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    notes TEXT,
    CONSTRAINT fk_presc_appointment FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_presc_doctor FOREIGN KEY (issued_by_doctor_id) REFERENCES doctors(doctor_id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Medications master list
CREATE TABLE medications (
    medication_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    description TEXT,
    manufacturer VARCHAR(255),
    UNIQUE KEY uq_med_name (name)
) ENGINE=InnoDB;

-- Many-to-Many: prescriptions <-> medications (with dosage & duration)
CREATE TABLE prescription_medications (
    prescription_id INT NOT NULL,
    medication_id INT NOT NULL,
    dosage VARCHAR(100) NOT NULL,      -- e.g., '500 mg'
    frequency VARCHAR(100) NOT NULL,   -- e.g., 'Twice a day'
    duration VARCHAR(100) DEFAULT NULL, -- e.g., '5 days'
    instructions TEXT,
    PRIMARY KEY (prescription_id, medication_id),
    CONSTRAINT fk_pm_prescription FOREIGN KEY (prescription_id) REFERENCES prescriptions(prescription_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_pm_medication FOREIGN KEY (medication_id) REFERENCES medications(medication_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Billing / Payments table (simple)
CREATE TABLE invoices (
    invoice_id INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id INT DEFAULT NULL,
    patient_id INT NOT NULL,
    total_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    paid_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    status ENUM('Pending','Paid','Partial','Cancelled') DEFAULT 'Pending',
    issued_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_invoice_appointment FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_invoice_patient FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Simple Users table for staff/admin (One-to-One with doctors if desired via nullable doctor_id)
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL, -- store hashed passwords
    full_name VARCHAR(200),
    email VARCHAR(255) UNIQUE,
    role ENUM('Admin','Receptionist','Doctor','Nurse','Pharmacist') DEFAULT 'Receptionist',
    doctor_id INT DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_user_doctor FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Example indices for quick lookups
CREATE INDEX idx_patient_name ON patients (last_name, first_name);
CREATE INDEX idx_doctor_specialty ON doctors (specialty);

-- ========== Sample Data (optional) ==========
-- Insert some sample doctors
INSERT INTO doctors (first_name, last_name, specialty, phone, email)
VALUES
('Alice','Mwangi','Internal Medicine','+254700111222','alice.mwangi@clinic.example'),
('John','Otieno','Pediatrics','+254700333444','john.otieno@clinic.example');

-- Insert sample patients
INSERT INTO patients (first_name, last_name, gender, date_of_birth, phone, email)
VALUES
('Grace','Achieng','Female','1985-03-12','+254701000111','grace.achieng@example.com'),
('Mark','Kimani','Male','1992-11-05','+254701000222','mark.kimani@example.com');

-- Insert services
INSERT INTO services (name, description, base_fee)
VALUES
('General Consultation','Doctor consultation - general',1000.00),
('Child Consultation','Pediatrics consultation',800.00),
('X-Ray','Chest X-Ray',2500.00);

-- Link doctors to services
INSERT INTO doctor_services (doctor_id, service_id, fee_override)
VALUES
(1, 1, 1100.00),
(1, 3, NULL),
(2, 2, 850.00);

-- Rooms
INSERT INTO rooms (room_name, floor)
VALUES ('Consult Room 1','Ground'), ('Consult Room 2','First');

-- Create an appointment
INSERT INTO appointments (patient_id, doctor_id, service_id, room_id, appointment_start, appointment_end, status, notes)
VALUES
(1, 1, 1, 1, '2025-09-23 10:00:00', '2025-09-23 10:30:00', 'Scheduled', 'Follow-up visit');

-- Prescription for that appointment
INSERT INTO prescriptions (appointment_id, issued_by_doctor_id, issued_date, notes)
VALUES
(1, 1, '2025-09-23 10:15:00', 'Take medicines with food');

-- Some medications
INSERT INTO medications (name, description, manufacturer)
VALUES
('Amoxicillin','Antibiotic','PharmaCo'),
('Paracetamol','Analgesic and antipyretic','MediLabs');

-- Link medications to the prescription
INSERT INTO prescription_medications (prescription_id, medication_id, dosage, frequency, duration, instructions)
VALUES
(1, 1, '500 mg', '3 times a day', '7 days', 'After meals'),
(1, 2, '500 mg', 'As needed', '5 days', 'Max 4g per day');

-- Invoice
INSERT INTO invoices (appointment_id, patient_id, total_amount, paid_amount, status)
VALUES
(1, 1, 2100.00, 0.00, 'Pending');

-- User
INSERT INTO users (username, password_hash, full_name, email, role, doctor_id)
VALUES ('reception1', 'hashedpasswordhere', 'Reception Staff', 'reception@example.com', 'Receptionist', NULL),
       ('dralice', 'hashedpasswordhere', 'Dr Alice Mwangi', 'alice.mwangi@clinic.example', 'Doctor', 1);

-- End of schema file
