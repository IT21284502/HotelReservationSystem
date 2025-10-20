package org.example.database;

import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;

import java.sql.Connection;
import java.sql.SQLException;

public class DatabaseConnection {
    private static HikariDataSource dataSource;
    
    static {
        try {
            HikariConfig config = new HikariConfig();
            config.setJdbcUrl("jdbc:mysql://localhost:3306/hotel_reservation?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true");
            config.setUsername("root");
            config.setPassword("DDD96sql#");
            config.setDriverClassName("com.mysql.cj.jdbc.Driver");
            
            config.setMaximumPoolSize(10);
            config.setMinimumIdle(5);
            config.setConnectionTimeout(30000);
            config.setIdleTimeout(600000);
            config.setMaxLifetime(1800000);
            
            dataSource = new HikariDataSource(config);
            
            initializeDatabase();
            
        } catch (Exception e) {
            System.err.println("Failed to initialize database connection: " + e.getMessage());
            e.printStackTrace();
        }
    }
    
    public static Connection getConnection() throws SQLException {
        if (dataSource == null) {
            throw new SQLException("DataSource is not initialized");
        }
        return dataSource.getConnection();
    }
    
    public static void closeDataSource() {
        if (dataSource != null && !dataSource.isClosed()) {
            dataSource.close();
        }
    }
    
    private static void initializeDatabase() {
        try (Connection conn = getConnection()) {

            conn.createStatement().execute("CREATE DATABASE IF NOT EXISTS hotel_reservation");
            conn.createStatement().execute("USE hotel_reservation");
            
            createTables(conn);
            upgradeSchema(conn);
            
            insertSampleData(conn);
            
            System.out.println("Database initialized successfully!");
            
        } catch (SQLException e) {
            System.err.println("Failed to initialize database: " + e.getMessage());
            e.printStackTrace();
        }
    }
    
    private static void upgradeSchema(Connection conn) {
        try {
            // Ensure image_path columns can store long paths/URLs
            conn.createStatement().execute("ALTER TABLE hotels MODIFY image_path VARCHAR(512)");
        } catch (SQLException ignored) {
            // Column may already be wide enough or table may not exist yet
        }
        try {
            conn.createStatement().execute("ALTER TABLE rooms MODIFY image_path VARCHAR(512)");
        } catch (SQLException ignored) {
        }
        try {
            // Some older schemas might have amenities too short
            conn.createStatement().execute("ALTER TABLE rooms MODIFY amenities TEXT");
        } catch (SQLException ignored) {
        }
    }

    private static void createTables(Connection conn) throws SQLException {
        // Check if tables already exist
        try {
            var resultSet = conn.createStatement().executeQuery("SHOW TABLES LIKE 'hotels'");
            if (resultSet.next()) {
                System.out.println("Tables already exist, skipping table creation.");
                return;
            }
        } catch (SQLException e) {
            // Continue with table creation
        }
        
        System.out.println("Creating database tables...");
        
        // Create hotels table
        String createHotelsTable = """
            CREATE TABLE IF NOT EXISTS hotels (
                hotel_id VARCHAR(10) PRIMARY KEY,
                name VARCHAR(100) NOT NULL,
                location VARCHAR(100) NOT NULL,
                contact VARCHAR(20) NOT NULL,
                total_rooms INT NOT NULL,
                image_path TEXT
            )
        """;
        
        // Create rooms table
        String createRoomsTable = """
            CREATE TABLE IF NOT EXISTS rooms (
                room_id VARCHAR(10) PRIMARY KEY,
                room_number VARCHAR(20) NOT NULL,
                hotel_id VARCHAR(10) NOT NULL,
                room_type VARCHAR(50) NOT NULL,
                price DECIMAL(10,2) NOT NULL,
                status VARCHAR(20) NOT NULL,
                amenities TEXT,
                image_path TEXT,
                FOREIGN KEY (hotel_id) REFERENCES hotels(hotel_id) ON DELETE CASCADE
            )
        """;
        
        // Create admins table
        String createAdminsTable = """
            CREATE TABLE IF NOT EXISTS admins (
                admin_id VARCHAR(10) PRIMARY KEY,
                name VARCHAR(100) NOT NULL,
                email VARCHAR(100) UNIQUE NOT NULL,
                password VARCHAR(255) NOT NULL,
                role VARCHAR(20) NOT NULL
            )
        """;
        
        // Create tourists table
        String createTouristsTable = """
            CREATE TABLE IF NOT EXISTS tourists (
                tourist_id VARCHAR(10) PRIMARY KEY,
                name VARCHAR(100) NOT NULL,
                email VARCHAR(100) UNIQUE NOT NULL,
                phone VARCHAR(20) NOT NULL,
                password VARCHAR(255) NOT NULL
            )
        """;
        
        // Create reservations table
        String createReservationsTable = """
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
            )
        """;
        
        // Create payments table
        String createPaymentsTable = """
            CREATE TABLE IF NOT EXISTS payments (
                payment_id VARCHAR(10) PRIMARY KEY,
                reservation_id VARCHAR(10) NOT NULL,
                amount DECIMAL(10,2) NOT NULL,
                payment_method VARCHAR(50) NOT NULL,
                payment_date TIMESTAMP NOT NULL,
                status VARCHAR(20) NOT NULL,
                FOREIGN KEY (reservation_id) REFERENCES reservations(reservation_id) ON DELETE CASCADE
            )
        """;
        
        // Execute table creation
        conn.createStatement().execute(createHotelsTable);
        conn.createStatement().execute(createRoomsTable);
        conn.createStatement().execute(createAdminsTable);
        conn.createStatement().execute(createTouristsTable);
        conn.createStatement().execute(createReservationsTable);
        conn.createStatement().execute(createPaymentsTable);
    }
    
    private static void insertSampleData(Connection conn) throws SQLException {
        // Check if data already exists
        try {
            var resultSet = conn.createStatement().executeQuery("SELECT COUNT(*) FROM hotels");
            resultSet.next();
            if (resultSet.getInt(1) > 0) {
                System.out.println("Sample data already exists, skipping insertion.");
                return; // Data already exists
            }
        } catch (SQLException e) {
            // Table doesn't exist yet, continue with insertion
            System.out.println("Tables don't exist yet, will create them.");
        }
        
        // Insert sample hotels
        String insertHotels = """
            INSERT INTO hotels (hotel_id, name, location, contact, total_rooms, image_path) VALUES
            ('H0001', 'Hotel ABC', 'Kandy', '09878789877', 20000, 'images/hotel-photos/Hotel1.jpg'),
            ('H0002', 'Hotel Paradise', 'Colombo', '0112345678', 15000, 'images/hotel-photos/Hotel2.jpg'),
            ('H0003', 'Hotel Serenity', 'Galle', '0912345678', 12000, 'images/hotel-photos/Hotel3.jpg')
        """;
        
        // Insert sample rooms
        String insertRooms = """
            INSERT INTO rooms (room_id, room_number, hotel_id, room_type, price, status, amenities, image_path) VALUES
            ('HR0001', 'HR783', 'H0001', 'Standard', 20000.0, 'Booked', 'AC, WiFi', 'images/room-photos/room1.jpg'),
            ('HR0002', 'HR201', 'H0002', 'Deluxe', 15000.0, 'Available', 'AC, WiFi, TV', 'images/room-photos/room2.jpg'),
            ('HR0003', 'HR301', 'H0003', 'Suite', 25000.0, 'Available', 'AC, WiFi, TV, Mini Bar', 'images/room-photos/room3.jpg'),
            ('HR0004', 'HR101', 'H0001', 'Executive', 35000.0, 'Available', 'AC, WiFi, TV, Mini Bar, Balcony', 'images/room-photos/room4.jpg'),
            ('HR0005', 'HR102', 'H0002', 'Family Room', 18000.0, 'Available', 'AC, WiFi, TV, Extra Bed', 'images/room-photos/room5.jpg'),
            ('HR0006', 'HR103', 'H0003', 'Ocean View', 45000.0, 'Booked', 'AC, WiFi, TV, Mini Bar, Ocean View', 'images/room-photos/room6.jpg')
        """;
        
        // Insert sample admins
        String insertAdmins = """
            INSERT INTO admins (admin_id, name, email, password, role) VALUES
            ('A0001', 'Main Admin', 'admin@islandstay.com', 'admin123', 'MAIN'),
            ('A0002', 'Staff Admin', 'staff@islandstay.com', 'staff123', 'STAFF')
        """;
        
        // Insert sample tourists
        String insertTourists = """
            INSERT INTO tourists (tourist_id, name, email, phone, password) VALUES
            ('T0001', 'John Smith', 'john@email.com', '09878789877', 'password123'),
            ('T0002', 'Sarah Johnson', 'sarah@email.com', '0112345678', 'password456')
        """;
        
        // Insert sample reservations
        String insertReservations = """
            INSERT INTO reservations (reservation_id, tourist_id, room_id, status, total_amount, guests, check_in_date, check_out_date, payment_method, contact_phone, hotel_name_location) VALUES
            ('R0001', 'T0001', 'HR0001', 'Pending', 20000.0, 1, '2025-09-03', '2025-09-06', 'Pay on Arrive', '09878789877', 'Hotel ABC Kandy'),
            ('R0002', 'T0002', 'HR0002', 'Approved', 15000.0, 2, '2025-10-01', '2025-10-05', 'Paid', '0112345678', 'Hotel Paradise Colombo')
        """;
        
        // Insert sample payments
        String insertPayments = """
            INSERT INTO payments (payment_id, reservation_id, amount, payment_method, payment_date, status) VALUES
            ('P0001', 'R0002', 15000.0, 'Credit Card', NOW() - INTERVAL 2 DAY, 'Completed')
        """;
        
        // Execute inserts
        conn.createStatement().execute(insertHotels);
        conn.createStatement().execute(insertRooms);
        conn.createStatement().execute(insertAdmins);
        conn.createStatement().execute(insertTourists);
        conn.createStatement().execute(insertReservations);
        conn.createStatement().execute(insertPayments);
    }
}
