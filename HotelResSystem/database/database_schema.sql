
CREATE DATABASE IF NOT EXISTS hotel_reservation_db;
USE hotel_reservation_db;

CREATE TABLE IF NOT EXISTS hotels (
    hotel_id VARCHAR(10) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    location VARCHAR(100) NOT NULL,
    contact VARCHAR(20) NOT NULL,
    total_rooms INT NOT NULL,
    image_path VARCHAR(255)
);

CREATE TABLE IF NOT EXISTS rooms (
    room_id VARCHAR(10) PRIMARY KEY,
    room_number VARCHAR(20) NOT NULL,
    hotel_id VARCHAR(10) NOT NULL,
    room_type VARCHAR(50) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    status VARCHAR(20) NOT NULL,
    amenities TEXT,
    image_path VARCHAR(255),
    FOREIGN KEY (hotel_id) REFERENCES hotels(hotel_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS admins (
    admin_id VARCHAR(10) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL
);

CREATE TABLE IF NOT EXISTS tourists (
    tourist_id VARCHAR(10) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20) NOT NULL,
    password VARCHAR(255) NOT NULL
);

CREATE TABLE IF NOT EXISTS reservations (
    reservation_id VARCHAR(10) PRIMARY KEY,
    tourist_id VARCHAR(10) NOT NULL,
    room_id VARCHAR(10) NOT NULL,
    status VARCHAR(20) NOT NULL,
    total_amount DECIMAL(10,2) NOT NULL,
    guests INT NOT NULL,
    check_in_date DATE NOT NULL,
    check_out_date DATE NOT NULL,
    payment_method VARCHAR(50),
    contact_phone VARCHAR(20),
    hotel_name_location VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (tourist_id) REFERENCES tourists(tourist_id) ON DELETE CASCADE,
    FOREIGN KEY (room_id) REFERENCES rooms(room_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS payments (
    payment_id VARCHAR(10) PRIMARY KEY,
    reservation_id VARCHAR(10) NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_method VARCHAR(50) NOT NULL,
    payment_date TIMESTAMP NOT NULL,
    status VARCHAR(20) NOT NULL,
    FOREIGN KEY (reservation_id) REFERENCES reservations(reservation_id) ON DELETE CASCADE
);

INSERT INTO hotels (hotel_id, name, location, contact, total_rooms, image_path) VALUES
('H0001', 'Hotel ABC', 'Kandy', '09878789877', 20000, 'images/hotel-photos/Hotel1.jpg'),
('H0002', 'Hotel Paradise', 'Colombo', '0112345678', 15000, 'images/hotel-photos/Hotel2.jpg'),
('H0003', 'Hotel Serenity', 'Galle', '0912345678', 12000, 'images/hotel-photos/Hotel3.jpg');

INSERT INTO rooms (room_id, room_number, hotel_id, room_type, price, status, amenities, image_path) VALUES
('HR0001', 'HR783', 'H0001', 'Standard', 20000.0, 'Booked', 'AC, WiFi', 'images/room-photos/room1.jpg'),
('HR0002', 'HR201', 'H0002', 'Deluxe', 15000.0, 'Available', 'AC, WiFi, TV', 'images/room-photos/room2.jpg'),
('HR0003', 'HR301', 'H0003', 'Suite', 25000.0, 'Available', 'AC, WiFi, TV, Mini Bar', 'images/room-photos/room3.jpg'),
('HR0004', 'HR101', 'H0001', 'Executive', 35000.0, 'Available', 'AC, WiFi, TV, Mini Bar, Balcony', 'images/room-photos/room4.jpg'),
('HR0005', 'HR102', 'H0002', 'Family Room', 18000.0, 'Available', 'AC, WiFi, TV, Extra Bed', 'images/room-photos/room5.jpg'),
('HR0006', 'HR103', 'H0003', 'Ocean View', 45000.0, 'Booked', 'AC, WiFi, TV, Mini Bar, Ocean View', 'images/room-photos/room6.jpg');

INSERT INTO admins (admin_id, name, email, password, role) VALUES
('A0001', 'Main Admin', 'admin@islandstay.com', 'admin123', 'MAIN'),
('A0002', 'Staff Admin', 'staff@islandstay.com', 'staff123', 'STAFF');

INSERT INTO tourists (tourist_id, name, email, phone, password) VALUES
('T0001', 'John Smith', 'john@email.com', '09878789877', 'password123'),
('T0002', 'Sarah Johnson', 'sarah@email.com', '0112345678', 'password456');

INSERT INTO reservations (reservation_id, tourist_id, room_id, status, total_amount, guests, check_in_date, check_out_date, payment_method, contact_phone, hotel_name_location) VALUES
('R0001', 'T0001', 'HR0001', 'Pending', 20000.0, 1, '2025-09-03', '2025-09-06', 'Pay on Arrive', '09878789877', 'Hotel ABC Kandy'),
('R0002', 'T0002', 'HR0002', 'Approved', 15000.0, 2, '2025-10-01', '2025-10-05', 'Paid', '0112345678', 'Hotel Paradise Colombo');

INSERT INTO payments (payment_id, reservation_id, amount, payment_method, payment_date, status) VALUES
('P0001', 'R0002', 15000.0, 'Credit Card', NOW() - INTERVAL 2 DAY, 'Completed');

DROP FUNCTION IF EXISTS get_system_avg_price;
DROP FUNCTION IF EXISTS get_cheapest_room_hotel;
DROP FUNCTION IF EXISTS get_expensive_room_hotel;

DELIMITER $$

CREATE FUNCTION get_system_avg_price()
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
    DECLARE avg_price DECIMAL(10,2);
    SELECT COALESCE(AVG(price), 0) INTO avg_price FROM rooms;
    RETURN avg_price;
END$$

CREATE FUNCTION get_cheapest_room_hotel()
RETURNS VARCHAR(100)
READS SQL DATA
BEGIN
    DECLARE hotel_name VARCHAR(100);
    SELECT h.name INTO hotel_name
    FROM rooms r
    JOIN hotels h ON r.hotel_id = h.hotel_id
    ORDER BY r.price ASC LIMIT 1;
    RETURN hotel_name;
END$$

CREATE FUNCTION get_expensive_room_hotel()
RETURNS VARCHAR(100)
READS SQL DATA
BEGIN
    DECLARE hotel_name VARCHAR(100);
    SELECT h.name INTO hotel_name
    FROM rooms r
    JOIN hotels h ON r.hotel_id = h.hotel_id
    ORDER BY r.price DESC LIMIT 1;
    RETURN hotel_name;
END$$

DELIMITER ;

DROP TRIGGER IF EXISTS check_unique_contact_insert;
DROP TRIGGER IF EXISTS check_unique_contact_update;

DELIMITER $$

CREATE TRIGGER check_unique_contact_insert
BEFORE INSERT ON hotels
FOR EACH ROW
BEGIN
    DECLARE contact_count INT;
    SELECT COUNT(*) INTO contact_count
    FROM hotels
    WHERE contact = NEW.contact;
    IF contact_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Contact number already in use by another hotel';
    END IF;
END$$

CREATE TRIGGER check_unique_contact_update
BEFORE UPDATE ON hotels
FOR EACH ROW
BEGIN
    DECLARE contact_count INT;
    SELECT COUNT(*) INTO contact_count
    FROM hotels
    WHERE contact = NEW.contact AND hotel_id != NEW.hotel_id;
    IF contact_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Contact number already in use by another hotel';
    END IF;
END$$

DELIMITER ;
