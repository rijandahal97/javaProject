CREATE DATABASE IF NOT EXISTS queuesmart;
USE queuesmart;

-- Drop existing tables to ensure a clean slate
SET FOREIGN_KEY_CHECKS=0;
DROP TABLE IF EXISTS feedback;
DROP TABLE IF EXISTS queue_entries;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS services;
DROP TABLE IF EXISTS users;
SET FOREIGN_KEY_CHECKS=1;

CREATE TABLE IF NOT EXISTS users (
                                     id INT AUTO_INCREMENT PRIMARY KEY,
                                     full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    phone VARCHAR(15) NOT NULL UNIQUE,
    role ENUM('CUSTOMER', 'PROVIDER', 'ADMIN') NOT NULL,
    status ENUM('PENDING', 'APPROVED', 'SUSPENDED') DEFAULT 'PENDING',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    );

CREATE TABLE IF NOT EXISTS services (
                                        id INT AUTO_INCREMENT PRIMARY KEY,
                                        provider_id INT NOT NULL,
                                        service_name VARCHAR(100) NOT NULL,
    description TEXT,
    category VARCHAR(50),
    price DECIMAL(10, 2) DEFAULT 0.00,
    duration_minutes INT DEFAULT 30,
    capacity_per_slot INT DEFAULT 1,
    status ENUM('ACTIVE', 'INACTIVE', 'PENDING_APPROVAL') DEFAULT 'PENDING_APPROVAL',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (provider_id) REFERENCES users(id) ON DELETE CASCADE
    );

CREATE TABLE IF NOT EXISTS bookings (
                                        id INT AUTO_INCREMENT PRIMARY KEY,
                                        customer_id INT NOT NULL,
                                        service_id INT NOT NULL,
                                        booking_date DATE NOT NULL,
                                        time_slot TIME NOT NULL,
                                        status ENUM('PENDING', 'CONFIRMED', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED') DEFAULT 'PENDING',
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE CASCADE
    );

CREATE TABLE IF NOT EXISTS queue_entries (
                                             id INT AUTO_INCREMENT PRIMARY KEY,
                                             booking_id INT NULL,
                                             service_id INT NOT NULL,
                                             customer_id INT NOT NULL,
                                             queue_number INT NOT NULL,
                                             estimated_wait_minutes INT DEFAULT 0,
                                             status ENUM('WAITING', 'SERVING', 'COMPLETED', 'SKIPPED') DEFAULT 'WAITING',
    joined_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    served_at TIMESTAMP NULL,
    FOREIGN KEY (booking_id) REFERENCES bookings(id) ON DELETE SET NULL,
    FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE CASCADE,
    FOREIGN KEY (customer_id) REFERENCES users(id) ON DELETE CASCADE
    );

-- Insert default admin if not exists (Password is 'Admin@123' hashed)
INSERT INTO users (full_name, email, password, phone, role, status)
SELECT 'Admin User', 'admin@qs.com', '$2a$12$MUPpNklmYjtxOa5Rs0tEqeJQekgB0yvbWqiLgYPjhmUfMvXeCMAyy', '9800000000', 'ADMIN', 'APPROVED'
    WHERE NOT EXISTS (SELECT id FROM users WHERE email = 'admin@qs.com');

CREATE TABLE IF NOT EXISTS feedback (
                                        id INT AUTO_INCREMENT PRIMARY KEY,
                                        customer_id INT NOT NULL,
                                        service_id INT NOT NULL,
                                        provider_id INT NOT NULL,
                                        rating INT NOT NULL CHECK (rating >= 1 AND rating <= 5),
    comments TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE CASCADE,
    FOREIGN KEY (provider_id) REFERENCES users(id) ON DELETE CASCADE
    );

-- Dummy data for Distinction Level presentation

-- 1. Insert Providers
INSERT INTO users (full_name, email, password, phone, role, status) VALUES 
('Medical Center', 'provider@qs.com', '$2a$12$MUPpNklmYjtxOa5Rs0tEqeJQekgB0yvbWqiLgYPjhmUfMvXeCMAyy', '9800000001', 'PROVIDER', 'APPROVED'),
('City Clinic', 'clinic@qs.com', '$2a$12$MUPpNklmYjtxOa5Rs0tEqeJQekgB0yvbWqiLgYPjhmUfMvXeCMAyy', '9800000002', 'PROVIDER', 'APPROVED')
ON DUPLICATE KEY UPDATE id=id;

-- 2. Insert Customer (samba pokharel)
INSERT INTO users (full_name, email, password, phone, role, status) VALUES 
('samba pokharel', 'samba@qs.com', '$2a$12$MUPpNklmYjtxOa5Rs0tEqeJQekgB0yvbWqiLgYPjhmUfMvXeCMAyy', '9800000003', 'CUSTOMER', 'APPROVED'),
('Dipisha Timsina', 'dipisha@qs.com', '$2a$12$MUPpNklmYjtxOa5Rs0tEqeJQekgB0yvbWqiLgYPjhmUfMvXeCMAyy', '9800000004', 'CUSTOMER', 'APPROVED')
ON DUPLICATE KEY UPDATE id=id;

-- 3. Insert Services
INSERT INTO services (provider_id, service_name, description, category, price, duration_minutes, capacity_per_slot, status) VALUES 
((SELECT id FROM users WHERE email='provider@qs.com'), 'Dental Checkup', 'Comprehensive dental examination.', 'Healthcare', 25.00, 30, 1, 'ACTIVE'),
((SELECT id FROM users WHERE email='clinic@qs.com'), 'General Doctor Consultation', 'Consultation with a general physician.', 'Healthcare', 20.00, 20, 1, 'ACTIVE');

-- 4. Insert Past Queue Entries for 'samba pokharel'
INSERT INTO bookings (customer_id, service_id, booking_date, time_slot, status, notes) VALUES
((SELECT id FROM users WHERE email='samba@qs.com'), (SELECT id FROM services WHERE service_name='Dental Checkup'), '2026-04-26', '10:00:00', 'COMPLETED', ''),
((SELECT id FROM users WHERE email='samba@qs.com'), (SELECT id FROM services WHERE service_name='General Doctor Consultation'), '2026-04-26', '11:00:00', 'COMPLETED', '');

INSERT INTO queue_entries (booking_id, service_id, customer_id, queue_number, status, joined_at) VALUES 
((SELECT id FROM bookings WHERE time_slot='10:00:00' AND customer_id=(SELECT id FROM users WHERE email='samba@qs.com') LIMIT 1), (SELECT id FROM services WHERE service_name='Dental Checkup'), (SELECT id FROM users WHERE email='samba@qs.com'), 1, 'COMPLETED', '2026-04-26 22:13:28'),
((SELECT id FROM bookings WHERE time_slot='11:00:00' AND customer_id=(SELECT id FROM users WHERE email='samba@qs.com') LIMIT 1), (SELECT id FROM services WHERE service_name='General Doctor Consultation'), (SELECT id FROM users WHERE email='samba@qs.com'), 1, 'COMPLETED', '2026-04-26 22:06:44');

-- 5. Insert Feedback
INSERT INTO feedback (customer_id, service_id, provider_id, rating, comments, created_at) VALUES 
((SELECT id FROM users WHERE email='samba@qs.com'), (SELECT id FROM services WHERE service_name='Dental Checkup'), (SELECT id FROM users WHERE email='provider@qs.com'), 4, 'Good enough', '2026-04-26 22:31:25');
