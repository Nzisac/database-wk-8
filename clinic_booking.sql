-- Create the database --
CREATE DATABASE clinic_booking_db;
USE clinic_booking_db;

-- Patients (one patient can have many appointments)
CREATE TABLE patients (
  patient_id     INT AUTO_INCREMENT PRIMARY KEY,
  first_name     VARCHAR(50)  NOT NULL,
  last_name      VARCHAR(50)  NOT NULL,
  dob            DATE         NOT NULL,
  phone          VARCHAR(20)  NOT NULL,
  email          VARCHAR(100) NOT NULL,
  created_at     TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE (email)
);

-- Sample data for patients --
INSERT INTO patients (first_name, last_name, dob, phone, email)
VALUES ('Grace','Njeri','1992-03-10','+254711111111','grace.njeri@email.test');

-- Doctors (one doctor can have many appointments)
CREATE TABLE doctors (
  doctor_id   INT AUTO_INCREMENT PRIMARY KEY,
  first_name  VARCHAR(50)  NOT NULL,
  last_name   VARCHAR(50)  NOT NULL,
  phone       VARCHAR(20),
  email       VARCHAR(100) NOT NULL,
  active      TINYINT(1)   NOT NULL DEFAULT 1,
  created_at  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE (email)
);

-- Sample data for doctors --
INSERT INTO doctors (first_name, last_name, phone, email)
VALUES ('Asha','Juma','+254700000001','asha.juma@clinic.test'),
       ('James','Okello','+254700000002','james.okello@clinic.test');

-- Specialties (e.g., Cardiology, Pediatrics)
CREATE TABLE specialties (
  specialty_id INT AUTO_INCREMENT PRIMARY KEY,
  name         VARCHAR(100) NOT NULL,
  UNIQUE (name)
);

-- Sample specialties entry --
INSERT INTO specialties (name)
VALUES ('Cardiology'), ('Pediatrics'), ('Dermatology');

-- Rooms (to book a physical room) --
CREATE TABLE rooms (
  room_id   INT AUTO_INCREMENT PRIMARY KEY,
  room_name VARCHAR(50) NOT NULL,
  UNIQUE (room_name)
);

-- Sample rooms entry --
INSERT INTO rooms (room_name) VALUES ('Room 1'), ('Room 2');

-- ONE-TO-ONE example: each patient has at most one insurance profile
-- PK = FK pattern enforces 1:1

CREATE TABLE patient_insurance (
  patient_id        INT PRIMARY KEY,
  insurance_company VARCHAR(100) NOT NULL,
  policy_number     VARCHAR(100) NOT NULL,
  UNIQUE (policy_number),
  CONSTRAINT fk_pi_patient
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
);

-- Sample data for patient insurance --

INSERT INTO patient_insurance (patient_id, insurance_company, policy_number)
VALUES (1, 'NHIF', 'UAP');

-- MANY-TO-MANY example: a doctor can have many specialties; a specialty can belong to many doctors
CREATE TABLE doctor_specialties (
  doctor_id    INT NOT NULL,
  specialty_id INT NOT NULL,
  PRIMARY KEY (doctor_id, specialty_id),
  CONSTRAINT fk_ds_doctor
  FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id),
  CONSTRAINT fk_ds_specialty
  FOREIGN KEY (specialty_id) REFERENCES specialties(specialty_id)
);

-- map doctors to specialties (M–M)
INSERT INTO doctor_specialties (doctor_id, specialty_id)
VALUES
  (1, 1), -- Dr. Asha -> Cardiology
  (2, 2); -- Dr. James -> Pediatrics

-- Appointments (ONE-TO-MANY from patients and doctors)
-- A patient has many appointments; a doctor has many appointments; optionally a room

CREATE TABLE appointments (
  appointment_id INT AUTO_INCREMENT PRIMARY KEY,
  patient_id     INT NOT NULL,
  doctor_id      INT NOT NULL,
  room_id        INT NULL,
  scheduled_at   DATETIME NOT NULL,
  status         ENUM('scheduled','completed','cancelled') NOT NULL DEFAULT 'scheduled',
  notes          TEXT,
  -- simple uniqueness to avoid double-booking the same doctor at the exact same time
  UNIQUE (doctor_id, scheduled_at),
  CONSTRAINT fk_appt_patient
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
    ON DELETE RESTRICT,
  CONSTRAINT fk_appt_doctor
    FOREIGN KEY (doctor_id)  REFERENCES doctors(doctor_id)
    ON DELETE RESTRICT,
  CONSTRAINT fk_appt_room
    FOREIGN KEY (room_id)    REFERENCES rooms(room_id)
);

INSERT INTO appointments
  (patient_id, doctor_id, room_id, scheduled_at, status, notes)
VALUES
  (1, 1, 1, '2025-09-20 10:00:00', 'scheduled', 'Initial cardiology consult'),
  (1, 2, 2, '2025-09-22 14:30:00', 'completed', 'Follow-up visit');

