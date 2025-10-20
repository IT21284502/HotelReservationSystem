package org.example.database;

import org.example.model.Admin;
import org.example.model.Hotel;
import org.example.model.Room;
import org.example.model.Tourist;
import org.example.model.Reservation;
import org.example.model.Payment;

import java.sql.*;
import java.util.*;
import java.time.LocalDate;
import java.time.LocalDateTime;

public class DatabaseManager {
    private static DatabaseManager instance;
    private int hotelIdCounter = 1;
    private int roomIdCounter = 1;
    private int adminIdCounter = 1;
    private int touristIdCounter = 1;
    private int reservationIdCounter = 1;
    private int paymentIdCounter = 1;

    private DatabaseManager() {
        initializeDatabaseFeatures();
        initializeCounters();
    }

    private void initializeDatabaseFeatures() {
        try (Connection conn = DatabaseConnection.getConnection()) {
            String createFunction1SQL = 
                "CREATE FUNCTION IF NOT EXISTS get_system_avg_price() " +
                "RETURNS DECIMAL(10,2) " +
                "READS SQL DATA " +
                "BEGIN " +
                "    DECLARE avg_price DECIMAL(10,2); " +
                "    SELECT COALESCE(AVG(price), 0) INTO avg_price FROM rooms; " +
                "    RETURN avg_price; " +
                "END";
            
            String createFunction2SQL = 
                "CREATE FUNCTION IF NOT EXISTS get_cheapest_room_hotel() " +
                "RETURNS VARCHAR(100) " +
                "READS SQL DATA " +
                "BEGIN " +
                "    DECLARE hotel_name VARCHAR(100); " +
                "    SELECT h.name INTO hotel_name " +
                "    FROM rooms r " +
                "    JOIN hotels h ON r.hotel_id = h.hotel_id " +
                "    ORDER BY r.price ASC LIMIT 1; " +
                "    RETURN hotel_name; " +
                "END";
            
            String createFunction3SQL = 
                "CREATE FUNCTION IF NOT EXISTS get_expensive_room_hotel() " +
                "RETURNS VARCHAR(100) " +
                "READS SQL DATA " +
                "BEGIN " +
                "    DECLARE hotel_name VARCHAR(100); " +
                "    SELECT h.name INTO hotel_name " +
                "    FROM rooms r " +
                "    JOIN hotels h ON r.hotel_id = h.hotel_id " +
                "    ORDER BY r.price DESC LIMIT 1; " +
                "    RETURN hotel_name; " +
                "END";
            
            try {
                conn.createStatement().execute(createFunction1SQL);
                conn.createStatement().execute(createFunction2SQL);
                conn.createStatement().execute(createFunction3SQL);
            } catch (SQLException e) {
                if (!e.getMessage().contains("already exists")) {
                    System.err.println("Note: Function creation skipped (may already exist)");
                }
            }
            
            try {
                conn.createStatement().execute("DROP TRIGGER IF EXISTS log_hotel_insert");
                conn.createStatement().execute("DROP TRIGGER IF EXISTS log_hotel_delete");
                conn.createStatement().execute("DROP TRIGGER IF EXISTS validate_room_price_insert");
                conn.createStatement().execute("DROP TRIGGER IF EXISTS validate_room_price_update");
            } catch (SQLException e) {
            }
            
            String createTriggerInsertSQL = 
                "CREATE TRIGGER IF NOT EXISTS check_unique_contact_insert " +
                "BEFORE INSERT ON hotels " +
                "FOR EACH ROW " +
                "BEGIN " +
                "    DECLARE contact_count INT; " +
                "    SELECT COUNT(*) INTO contact_count " +
                "    FROM hotels " +
                "    WHERE contact = NEW.contact; " +
                "    IF contact_count > 0 THEN " +
                "        SIGNAL SQLSTATE '45000' " +
                "        SET MESSAGE_TEXT = 'Contact number already in use by another hotel'; " +
                "    END IF; " +
                "END";
            
            String createTriggerUpdateSQL = 
                "CREATE TRIGGER IF NOT EXISTS check_unique_contact_update " +
                "BEFORE UPDATE ON hotels " +
                "FOR EACH ROW " +
                "BEGIN " +
                "    DECLARE contact_count INT; " +
                "    SELECT COUNT(*) INTO contact_count " +
                "    FROM hotels " +
                "    WHERE contact = NEW.contact AND hotel_id != NEW.hotel_id; " +
                "    IF contact_count > 0 THEN " +
                "        SIGNAL SQLSTATE '45000' " +
                "        SET MESSAGE_TEXT = 'Contact number already in use by another hotel'; " +
                "    END IF; " +
                "END";
            
            try {
                conn.createStatement().execute(createTriggerInsertSQL);
                conn.createStatement().execute(createTriggerUpdateSQL);
            } catch (SQLException e) {
                if (!e.getMessage().contains("already exists")) {
                    System.err.println("Note: Trigger creation skipped (may already exist)");
                }
            }
            
            System.out.println("Database features initialized successfully!");
            
        } catch (SQLException e) {
            System.err.println("Error initializing database features: " + e.getMessage());
        }
    }

    public static synchronized DatabaseManager getInstance() {
        if (instance == null) {
            instance = new DatabaseManager();
        }
        return instance;
    }

    private void initializeCounters() {
        try (Connection conn = DatabaseConnection.getConnection()) {
            hotelIdCounter = getMaxIdFromTable(conn, "hotels", "hotel_id", "H") + 1;
            roomIdCounter = getMaxIdFromTable(conn, "rooms", "room_id", "HR") + 1;
            adminIdCounter = getMaxIdFromTable(conn, "admins", "admin_id", "A") + 1;
            touristIdCounter = getMaxIdFromTable(conn, "tourists", "tourist_id", "T") + 1;
            reservationIdCounter = getMaxIdFromTable(conn, "reservations", "reservation_id", "R") + 1;
            paymentIdCounter = getMaxIdFromTable(conn, "payments", "payment_id", "P") + 1;
        } catch (SQLException e) {
            System.err.println("Failed to initialize counters: " + e.getMessage());
        }
    }

    private int getMaxIdFromTable(Connection conn, String tableName, String idColumn, String prefix) throws SQLException {
        String sql = "SELECT MAX(CAST(SUBSTRING(" + idColumn + ", " + (prefix.length() + 1) + ") AS UNSIGNED)) FROM " + tableName;
        try (PreparedStatement stmt = conn.prepareStatement(sql)) {
            ResultSet rs = stmt.executeQuery();
            if (rs.next() && rs.getObject(1) != null) {
                return rs.getInt(1);
            }
        }
        return 0;
    }

    public List<Hotel> getAllHotels() {
        List<Hotel> hotels = new ArrayList<>();
        String sql = "SELECT * FROM hotels ORDER BY hotel_id";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            
            while (rs.next()) {
                Hotel hotel = new Hotel();
                hotel.setHotelId(rs.getString("hotel_id"));
                hotel.setName(rs.getString("name"));
                hotel.setLocation(rs.getString("location"));
                hotel.setContact(rs.getString("contact"));
                hotel.setTotalRooms(rs.getInt("total_rooms"));
                hotel.setImagePath(rs.getString("image_path"));
                hotels.add(hotel);
            }
        } catch (SQLException e) {
            System.err.println("Error getting all hotels: " + e.getMessage());
        }
        return hotels;
    }

    public Hotel getHotelById(String hotelId) {
        String sql = "SELECT * FROM hotels WHERE hotel_id = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, hotelId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    Hotel hotel = new Hotel();
                    hotel.setHotelId(rs.getString("hotel_id"));
                    hotel.setName(rs.getString("name"));
                    hotel.setLocation(rs.getString("location"));
                    hotel.setContact(rs.getString("contact"));
                    hotel.setTotalRooms(rs.getInt("total_rooms"));
                    hotel.setImagePath(rs.getString("image_path"));
                    return hotel;
                }
            }
        } catch (SQLException e) {
            System.err.println("Error getting hotel by ID: " + e.getMessage());
        }
        return null;
    }

    public Hotel addHotel(Hotel hotel) {
        if (hotel.getHotelId() == null || hotel.getHotelId().isEmpty()) {
            hotel.setHotelId("H" + String.format("%04d", hotelIdCounter++));
        }
        
        String sql = "INSERT INTO hotels (hotel_id, name, location, contact, total_rooms, image_path) VALUES (?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, hotel.getHotelId());
            stmt.setString(2, hotel.getName());
            stmt.setString(3, hotel.getLocation());
            stmt.setString(4, hotel.getContact());
            stmt.setInt(5, hotel.getTotalRooms());
            stmt.setString(6, hotel.getImagePath());
            
            stmt.executeUpdate();
            return hotel;
        } catch (SQLException e) {
            System.err.println("Error adding hotel: " + e.getMessage());
            return null;
        }
    }

    public Hotel updateHotel(Hotel hotel) {
        String sql = "UPDATE hotels SET name = ?, location = ?, contact = ?, total_rooms = ?, image_path = ? WHERE hotel_id = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, hotel.getName());
            stmt.setString(2, hotel.getLocation());
            stmt.setString(3, hotel.getContact());
            stmt.setInt(4, hotel.getTotalRooms());
            stmt.setString(5, hotel.getImagePath());
            stmt.setString(6, hotel.getHotelId());
            
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0 ? hotel : null;
        } catch (SQLException e) {
            System.err.println("Error updating hotel: " + e.getMessage());
            return null;
        }
    }

    public boolean deleteHotel(String hotelId) {
        String sql = "DELETE FROM hotels WHERE hotel_id = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, hotelId);
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0;
        } catch (SQLException e) {
            System.err.println("Error deleting hotel: " + e.getMessage());
            return false;
        }
    }

    public List<Room> getAllRooms() {
        List<Room> rooms = new ArrayList<>();
        String sql = "SELECT * FROM rooms ORDER BY room_id";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            
            while (rs.next()) {
                Room room = new Room();
                room.setRoomId(rs.getString("room_id"));
                room.setRoomNumber(rs.getString("room_number"));
                room.setHotelId(rs.getString("hotel_id"));
                room.setType(rs.getString("room_type"));
                room.setPrice(rs.getDouble("price"));
                room.setAvailability(rs.getString("status"));
                room.setFacilities(rs.getString("amenities"));
                room.setImagePath(rs.getString("image_path"));
                rooms.add(room);
            }
        } catch (SQLException e) {
            System.err.println("Error getting all rooms: " + e.getMessage());
        }
        return rooms;
    }

    public Room getRoomById(String roomId) {
        String sql = "SELECT * FROM rooms WHERE room_id = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, roomId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    Room room = new Room();
                    room.setRoomId(rs.getString("room_id"));
                    room.setRoomNumber(rs.getString("room_number"));
                    room.setHotelId(rs.getString("hotel_id"));
                    room.setType(rs.getString("room_type"));
                    room.setPrice(rs.getDouble("price"));
                    room.setAvailability(rs.getString("status"));
                    room.setFacilities(rs.getString("amenities"));
                    room.setImagePath(rs.getString("image_path"));
                    return room;
                }
            }
        } catch (SQLException e) {
            System.err.println("Error getting room by ID: " + e.getMessage());
        }
        return null;
    }

    public Room addRoom(Room room) {
        if (room.getRoomId() == null || room.getRoomId().isEmpty()) {
            room.setRoomId("HR" + String.format("%04d", roomIdCounter++));
        }
        
        String sql = "INSERT INTO rooms (room_id, room_number, hotel_id, room_type, price, status, amenities, image_path) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, room.getRoomId());
            stmt.setString(2, room.getRoomNumber());
            stmt.setString(3, room.getHotelId());
            stmt.setString(4, room.getType());
            stmt.setDouble(5, room.getPrice());
            stmt.setString(6, room.getAvailability());
            stmt.setString(7, room.getFacilities());
            stmt.setString(8, room.getImagePath());
            
            stmt.executeUpdate();
            return room;
        } catch (SQLException e) {
            System.err.println("Error adding room: " + e.getMessage());
            return null;
        }
    }

    public Room updateRoom(Room room) {
        String sql = "UPDATE rooms SET room_number = ?, hotel_id = ?, room_type = ?, price = ?, status = ?, amenities = ?, image_path = ? WHERE room_id = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, room.getRoomNumber());
            stmt.setString(2, room.getHotelId());
            stmt.setString(3, room.getType());
            stmt.setDouble(4, room.getPrice());
            stmt.setString(5, room.getAvailability());
            stmt.setString(6, room.getFacilities());
            stmt.setString(7, room.getImagePath());
            stmt.setString(8, room.getRoomId());
            
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0 ? room : null;
        } catch (SQLException e) {
            System.err.println("Error updating room: " + e.getMessage());
            return null;
        }
    }

    public boolean deleteRoom(String roomId) {
        String sql = "DELETE FROM rooms WHERE room_id = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, roomId);
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0;
        } catch (SQLException e) {
            System.err.println("Error deleting room: " + e.getMessage());
            return false;
        }
    }

    public Admin getAdminByEmail(String email) {
        String sql = "SELECT * FROM admins WHERE email = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, email);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    Admin admin = new Admin();
                    admin.setAdminId(rs.getString("admin_id"));
                    admin.setName(rs.getString("name"));
                    admin.setEmail(rs.getString("email"));
                    admin.setPassword(rs.getString("password"));
                    admin.setAdminType(rs.getString("role"));
                    return admin;
                }
            }
        } catch (SQLException e) {
            System.err.println("Error getting admin by email: " + e.getMessage());
        }
        return null;
    }

    public String getHotelNameById(String hotelId) {
        String sql = "SELECT name FROM hotels WHERE hotel_id = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, hotelId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getString("name");
                }
            }
        } catch (SQLException e) {
            System.err.println("Error getting hotel name: " + e.getMessage());
        }
        return "Unknown Hotel";
    }


    public List<Room> getRoomsByHotelId(String hotelId) {
        String sql = "SELECT * FROM rooms WHERE hotel_id = ? ORDER BY room_number";
        List<Room> rooms = new ArrayList<>();

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, hotelId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Room room = new Room();
                    room.setRoomId(rs.getString("room_id"));
                    room.setRoomNumber(rs.getString("room_number"));
                    room.setHotelId(rs.getString("hotel_id"));
                    room.setType(rs.getString("room_type"));
                    room.setPrice(rs.getDouble("price"));
                    room.setAvailability(rs.getString("status"));
                    room.setFacilities(rs.getString("amenities"));
                    room.setImagePath(rs.getString("image_path"));
                    rooms.add(room);
                }
            }
        } catch (SQLException e) {
            System.err.println("Error getting rooms by hotel ID: " + e.getMessage());
        }
        return rooms;
    }

    /**
     * Query 2- JOIN - Get rooms with hotel information
     */
    public List<Map<String, Object>> getRoomsWithHotelInfo() {
        List<Map<String, Object>> results = new ArrayList<>();
        String query = "SELECT h.hotel_name, h.location, r.room_id, r.room_number, " +
                "r.room_type, r.price_per_night, r.availability, r.facilities " +
                "FROM rooms r " +
                "INNER JOIN hotels h ON r.hotel_id = h.hotel_id " +
                "ORDER BY h.hotel_name, r.room_number";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                Map<String, Object> row = new HashMap<>();
                row.put("hotel_name", rs.getString("hotel_name"));
                row.put("location", rs.getString("location"));
                row.put("room_id", rs.getInt("room_id"));
                row.put("room_number", rs.getString("room_number"));
                row.put("room_type", rs.getString("room_type"));
                row.put("price_per_night", rs.getDouble("price_per_night"));
                row.put("availability", rs.getString("availability"));
                row.put("facilities", rs.getString("facilities"));
                results.add(row);
            }
        } catch (SQLException e) {
            System.err.println("Error in getRoomsWithHotelInfo: " + e.getMessage());
        }
        return results;
    }

    /**
     * Query 3: Aggregation - Get hotel statistics
     */
    public List<Map<String, Object>> getHotelStatistics() {
        List<Map<String, Object>> results = new ArrayList<>();
        String query = "SELECT h.hotel_name, h.location, " +
                "COUNT(r.room_id) AS total_rooms, " +
                "MIN(r.price_per_night) AS cheapest_room, " +
                "MAX(r.price_per_night) AS most_expensive_room, " +
                "AVG(r.price_per_night) AS average_price " +
                "FROM hotels h " +
                "LEFT JOIN rooms r ON h.hotel_id = r.hotel_id " +
                "GROUP BY h.hotel_id, h.hotel_name, h.location " +
                "ORDER BY average_price DESC";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                Map<String, Object> row = new HashMap<>();
                row.put("hotel_name", rs.getString("hotel_name"));
                row.put("location", rs.getString("location"));
                row.put("total_rooms", rs.getInt("total_rooms"));
                row.put("cheapest_room", rs.getDouble("cheapest_room"));
                row.put("most_expensive_room", rs.getDouble("most_expensive_room"));
                row.put("average_price", rs.getDouble("average_price"));
                results.add(row);
            }
        } catch (SQLException e) {
            System.err.println("Error in getHotelStatistics: " + e.getMessage());
        }
        return results;
    }

    public String getRoomNumberById(String roomId) {
        String sql = "SELECT room_number FROM rooms WHERE room_id = ?";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, roomId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getString("room_number");
                }
            }
        } catch (SQLException e) {
            System.err.println("Error getting room number: " + e.getMessage());
        }
        return "Unknown Room";
    }


    /**
     * Get average room price using subquery
     */
    public double getAverageRoomPrice() {
        String query = "SELECT AVG(price) AS avg_price FROM rooms";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {

            if (rs.next()) {
                return rs.getDouble("avg_price");
            }
        } catch (SQLException e) {
            System.err.println("Error getting average room price: " + e.getMessage());
            e.printStackTrace();
        }
        return 0;
    }

    /**
     * Function1 - Get system-wide average room price
     */

    public double getSystemAvgPrice() {
        String query = "SELECT get_system_avg_price() AS avg_price";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {

            if (rs.next()) {
                return rs.getDouble("avg_price");
            }
        } catch (SQLException e) {
            System.err.println("Error getting system avg price: " + e.getMessage());
        }
        return 0;
    }

    /**
     * FUNCTION2 - Get hotel name with cheapest room
     */
    public String getCheapestRoomHotel() {
        String query = "SELECT get_cheapest_room_hotel() AS hotel_name";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {

            if (rs.next()) {
                return rs.getString("hotel_name");
            }
        } catch (SQLException e) {
            System.err.println("Error getting cheapest room hotel: " + e.getMessage());
        }
        return null;
    }

    /**
     * FUNCTION3 - Get hotel name with most expensive room
     */
    public String getExpensiveRoomHotel() {
        String query = "SELECT get_expensive_room_hotel() AS hotel_name";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {

            if (rs.next()) {
                return rs.getString("hotel_name");
            }
        } catch (SQLException e) {
            System.err.println("Error getting expensive room hotel: " + e.getMessage());
        }
        return null;
    }

    /**
     * Get cheapest room price
     */
    public double getCheapestRoomPrice() {
        String query = "SELECT MIN(price) AS min_price FROM rooms";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {

            if (rs.next()) {
                return rs.getDouble("min_price");
            }
        } catch (SQLException e) {
            System.err.println("Error getting cheapest price: " + e.getMessage());
        }
        return 0;
    }

    /**
     * Get most expensive room price
     */
    public double getExpensiveRoomPrice() {
        String query = "SELECT MAX(price) AS max_price FROM rooms";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {

            if (rs.next()) {
                return rs.getDouble("max_price");
            }
        } catch (SQLException e) {
            System.err.println("Error getting expensive price: " + e.getMessage());
        }
        return 0;
    }

    // UNUSED - Not used anywhere
    /*public Admin getAdminById(String adminId) {
        String sql = "SELECT * FROM admins WHERE admin_id = ?";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, adminId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    Admin admin = new Admin();
                    admin.setAdminId(rs.getString("admin_id"));
                    admin.setName(rs.getString("name"));
                    admin.setEmail(rs.getString("email"));
                    admin.setPassword(rs.getString("password"));
                    admin.setAdminType(rs.getString("role"));
                    return admin;
                }
            }
        } catch (SQLException e) {
            System.err.println("Error getting admin by ID: " + e.getMessage());
        }
        return null;
    }*/

    // UNUSED - Only used in staff-admin-dashboard.jsp (not main admin)
    /*public List<Tourist> getAllTourists() {
        List<Tourist> tourists = new ArrayList<>();
        String sql = "SELECT * FROM tourists ORDER BY tourist_id";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            
            while (rs.next()) {
                Tourist tourist = new Tourist();
                tourist.setTouristId(rs.getString("tourist_id"));
                tourist.setName(rs.getString("name"));
                tourist.setEmail(rs.getString("email"));
                tourist.setPhone(rs.getString("phone"));
                tourist.setPassword(rs.getString("password"));
                tourists.add(tourist);
            }
        } catch (SQLException e) {
            System.err.println("Error getting all tourists: " + e.getMessage());
        }
        return tourists;
    }*/

    // UNUSED - Not used anywhere
    /*public Tourist getTouristById(String touristId) {
        String sql = "SELECT * FROM tourists WHERE tourist_id = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, touristId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    Tourist tourist = new Tourist();
                    tourist.setTouristId(rs.getString("tourist_id"));
                    tourist.setName(rs.getString("name"));
                    tourist.setEmail(rs.getString("email"));
                    tourist.setPhone(rs.getString("phone"));
                    tourist.setPassword(rs.getString("password"));
                    return tourist;
                }
            }
        } catch (SQLException e) {
            System.err.println("Error getting tourist by ID: " + e.getMessage());
        }
        return null;
    }*/

    // UNUSED - Not used anywhere
    /*public Tourist getTouristByEmail(String email) {
        String sql = "SELECT * FROM tourists WHERE email = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, email);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    Tourist tourist = new Tourist();
                    tourist.setTouristId(rs.getString("tourist_id"));
                    tourist.setName(rs.getString("name"));
                    tourist.setEmail(rs.getString("email"));
                    tourist.setPhone(rs.getString("phone"));
                    tourist.setPassword(rs.getString("password"));
                    return tourist;
                }
            }
        } catch (SQLException e) {
            System.err.println("Error getting tourist by email: " + e.getMessage());
        }
        return null;
    }*/

    // UNUSED - Not used anywhere
    /*public Tourist addTourist(Tourist tourist) {
        if (tourist.getTouristId() == null || tourist.getTouristId().isEmpty()) {
            tourist.setTouristId("T" + String.format("%04d", touristIdCounter++));
        }
        
        String sql = "INSERT INTO tourists (tourist_id, name, email, phone, password) VALUES (?, ?, ?, ?, ?)";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, tourist.getTouristId());
            stmt.setString(2, tourist.getName());
            stmt.setString(3, tourist.getEmail());
            stmt.setString(4, tourist.getPhone());
            stmt.setString(5, tourist.getPassword());
            
            stmt.executeUpdate();
            return tourist;
        } catch (SQLException e) {
            System.err.println("Error adding tourist: " + e.getMessage());
            return null;
        }
    }*/

    // UNUSED - Not used anywhere
    /*public Tourist updateTourist(Tourist tourist) {
        String sql = "UPDATE tourists SET name = ?, email = ?, phone = ?, password = ? WHERE tourist_id = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, tourist.getName());
            stmt.setString(2, tourist.getEmail());
            stmt.setString(3, tourist.getPhone());
            stmt.setString(4, tourist.getPassword());
            stmt.setString(5, tourist.getTouristId());
            
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0 ? tourist : null;
        } catch (SQLException e) {
            System.err.println("Error updating tourist: " + e.getMessage());
            return null;
        }
    }*/

    // UNUSED - Only used in staff-admin-dashboard.jsp (not main admin)
    /*public List<Reservation> getAllReservations() {
        List<Reservation> reservations = new ArrayList<>();
        String sql = "SELECT * FROM reservations ORDER BY reservation_id";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            
            while (rs.next()) {
                Reservation reservation = new Reservation();
                reservation.setReservationId(rs.getString("reservation_id"));
                reservation.setTouristId(rs.getString("tourist_id"));
                reservation.setRoomId(rs.getString("room_id"));
                reservation.setStatus(rs.getString("status"));
                reservation.setTotalPrice(rs.getDouble("total_amount"));
                reservation.setNumOfGuests(rs.getInt("guests"));
                reservation.setCheckInDate(rs.getDate("check_in_date").toLocalDate());
                reservation.setCheckOutDate(rs.getDate("check_out_date").toLocalDate());
                reservation.setPaymentStatus(rs.getString("payment_method"));
                reservation.setPhone(rs.getString("contact_phone"));
                reservation.setHotelNameLocation(rs.getString("hotel_name_location"));
                reservations.add(reservation);
            }
        } catch (SQLException e) {
            System.err.println("Error getting all reservations: " + e.getMessage());
        }
        return reservations;
    }*/

    // UNUSED - Not used anywhere
    /*public Reservation getReservationById(String reservationId) {
        String sql = "SELECT * FROM reservations WHERE reservation_id = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, reservationId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    Reservation reservation = new Reservation();
                    reservation.setReservationId(rs.getString("reservation_id"));
                    reservation.setTouristId(rs.getString("tourist_id"));
                    reservation.setRoomId(rs.getString("room_id"));
                    reservation.setStatus(rs.getString("status"));
                    reservation.setTotalPrice(rs.getDouble("total_amount"));
                    reservation.setNumOfGuests(rs.getInt("guests"));
                    reservation.setCheckInDate(rs.getDate("check_in_date").toLocalDate());
                    reservation.setCheckOutDate(rs.getDate("check_out_date").toLocalDate());
                    reservation.setPaymentStatus(rs.getString("payment_method"));
                    reservation.setPhone(rs.getString("contact_phone"));
                    reservation.setHotelNameLocation(rs.getString("hotel_name_location"));
                    return reservation;
                }
            }
        } catch (SQLException e) {
            System.err.println("Error getting reservation by ID: " + e.getMessage());
        }
        return null;
    }*/

    // UNUSED - Not used anywhere
    /*public List<Reservation> getReservationsByTouristId(String touristId) {
        List<Reservation> reservations = new ArrayList<>();
        String sql = "SELECT * FROM reservations WHERE tourist_id = ? ORDER BY reservation_id";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, touristId);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Reservation reservation = new Reservation();
                    reservation.setReservationId(rs.getString("reservation_id"));
                    reservation.setTouristId(rs.getString("tourist_id"));
                    reservation.setRoomId(rs.getString("room_id"));
                    reservation.setStatus(rs.getString("status"));
                    reservation.setTotalPrice(rs.getDouble("total_amount"));
                    reservation.setNumOfGuests(rs.getInt("guests"));
                    reservation.setCheckInDate(rs.getDate("check_in_date").toLocalDate());
                    reservation.setCheckOutDate(rs.getDate("check_out_date").toLocalDate());
                    reservation.setPaymentStatus(rs.getString("payment_method"));
                    reservation.setPhone(rs.getString("contact_phone"));
                    reservation.setHotelNameLocation(rs.getString("hotel_name_location"));
                    reservations.add(reservation);
                }
            }
        } catch (SQLException e) {
            System.err.println("Error getting reservations by tourist ID: " + e.getMessage());
        }
        return reservations;
    }*/

    // UNUSED - Not used anywhere
    /*public Reservation addReservation(Reservation reservation) {
        if (reservation.getReservationId() == null || reservation.getReservationId().isEmpty()) {
            reservation.setReservationId("R" + String.format("%04d", reservationIdCounter++));
        }
        
        String sql = "INSERT INTO reservations (reservation_id, tourist_id, room_id, status, total_amount, guests, check_in_date, check_out_date, payment_method, contact_phone, hotel_name_location) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, reservation.getReservationId());
            stmt.setString(2, reservation.getTouristId());
            stmt.setString(3, reservation.getRoomId());
            stmt.setString(4, reservation.getStatus());
            stmt.setDouble(5, reservation.getTotalPrice());
            stmt.setInt(6, reservation.getNumOfGuests());
            stmt.setDate(7, java.sql.Date.valueOf(reservation.getCheckInDate()));
            stmt.setDate(8, java.sql.Date.valueOf(reservation.getCheckOutDate()));
            stmt.setString(9, reservation.getPaymentStatus());
            stmt.setString(10, reservation.getPhone());
            stmt.setString(11, reservation.getHotelNameLocation());
            
            stmt.executeUpdate();
            return reservation;
        } catch (SQLException e) {
            System.err.println("Error adding reservation: " + e.getMessage());
            return null;
        }
    }*/

    // UNUSED - Not used anywhere
    /*public Reservation updateReservation(Reservation reservation) {
        String sql = "UPDATE reservations SET tourist_id = ?, room_id = ?, status = ?, total_amount = ?, guests = ?, check_in_date = ?, check_out_date = ?, payment_method = ?, contact_phone = ?, hotel_name_location = ? WHERE reservation_id = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, reservation.getTouristId());
            stmt.setString(2, reservation.getRoomId());
            stmt.setString(3, reservation.getStatus());
            stmt.setDouble(4, reservation.getTotalPrice());
            stmt.setInt(5, reservation.getNumOfGuests());
            stmt.setDate(6, java.sql.Date.valueOf(reservation.getCheckInDate()));
            stmt.setDate(7, java.sql.Date.valueOf(reservation.getCheckOutDate()));
            stmt.setString(8, reservation.getPaymentStatus());
            stmt.setString(9, reservation.getPhone());
            stmt.setString(10, reservation.getHotelNameLocation());
            stmt.setString(11, reservation.getReservationId());
            
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0 ? reservation : null;
        } catch (SQLException e) {
            System.err.println("Error updating reservation: " + e.getMessage());
            return null;
        }
    }*/

    // UNUSED - Not used anywhere
    /*public boolean deleteReservation(String reservationId) {
        String sql = "DELETE FROM reservations WHERE reservation_id = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, reservationId);
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0;
        } catch (SQLException e) {
            System.err.println("Error deleting reservation: " + e.getMessage());
            return false;
        }
    }*/

    // UNUSED - Not used anywhere
    /*public List<Payment> getAllPayments() {
        List<Payment> payments = new ArrayList<>();
        String sql = "SELECT * FROM payments ORDER BY payment_id";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            
            while (rs.next()) {
                Payment payment = new Payment();
                payment.setPaymentId(rs.getString("payment_id"));
                payment.setReservationId(rs.getString("reservation_id"));
                payment.setAmount(rs.getDouble("amount"));
                payment.setMethod(rs.getString("payment_method"));
                payment.setDateTime(rs.getTimestamp("payment_date").toLocalDateTime());
                payment.setStatus(rs.getString("status"));
                payments.add(payment);
            }
        } catch (SQLException e) {
            System.err.println("Error getting all payments: " + e.getMessage());
        }
        return payments;
    }*/

    // UNUSED - Not used anywhere
    /*public Payment getPaymentById(String paymentId) {
        String sql = "SELECT * FROM payments WHERE payment_id = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, paymentId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    Payment payment = new Payment();
                    payment.setPaymentId(rs.getString("payment_id"));
                    payment.setReservationId(rs.getString("reservation_id"));
                    payment.setAmount(rs.getDouble("amount"));
payment.setMethod(rs.getString("payment_method"));
                payment.setDateTime(rs.getTimestamp("payment_date").toLocalDateTime());
                    payment.setStatus(rs.getString("status"));
                    return payment;
                }
            }
        } catch (SQLException e) {
            System.err.println("Error getting payment by ID: " + e.getMessage());
        }
        return null;
    }*/

    // UNUSED - Not used anywhere
    /*public Payment getPaymentByReservationId(String reservationId) {
        String sql = "SELECT * FROM payments WHERE reservation_id = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, reservationId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    Payment payment = new Payment();
                    payment.setPaymentId(rs.getString("payment_id"));
                    payment.setReservationId(rs.getString("reservation_id"));
                    payment.setAmount(rs.getDouble("amount"));
payment.setMethod(rs.getString("payment_method"));
                payment.setDateTime(rs.getTimestamp("payment_date").toLocalDateTime());
                    payment.setStatus(rs.getString("status"));
                    return payment;
                }
            }
        } catch (SQLException e) {
            System.err.println("Error getting payment by reservation ID: " + e.getMessage());
        }
        return null;
    }*/

    // UNUSED - Not used anywhere
    /*public Payment addPayment(Payment payment) {
        if (payment.getPaymentId() == null || payment.getPaymentId().isEmpty()) {
            payment.setPaymentId("P" + String.format("%04d", paymentIdCounter++));
        }
        
        String sql = "INSERT INTO payments (payment_id, reservation_id, amount, payment_method, payment_date, status) VALUES (?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, payment.getPaymentId());
            stmt.setString(2, payment.getReservationId());
            stmt.setDouble(3, payment.getAmount());
            stmt.setString(4, payment.getMethod());
            stmt.setTimestamp(5, Timestamp.valueOf(payment.getDateTime()));
            stmt.setString(6, payment.getStatus());
            
            stmt.executeUpdate();
            return payment;
        } catch (SQLException e) {
            System.err.println("Error adding payment: " + e.getMessage());
            return null;
        }
    }*/




    // UNUSED - Not used anywhere
    /*public String getTouristNameById(String touristId) {
        String sql = "SELECT name FROM tourists WHERE tourist_id = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, touristId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getString("name");
                }
            }
        } catch (SQLException e) {
            System.err.println("Error getting tourist name: " + e.getMessage());
        }
        return "Unknown Tourist";
    }*/

    // UNUSED - Not used anywhere
    /*public String getTouristPhoneById(String touristId) {
        String sql = "SELECT phone FROM tourists WHERE tourist_id = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, touristId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getString("phone");
                }
            }
        } catch (SQLException e) {
            System.err.println("Error getting tourist phone: " + e.getMessage());
        }
        return "Unknown Phone";
    }*/
    


    // UNUSED - Not used anywhere
    /*
     * Query 4: GROUP BY with HAVING - Get large hotels (>3 rooms)
     * Used in: Dashboard to filter major properties
     */
    /*public List<Map<String, Object>> getLargeHotels() {
        List<Map<String, Object>> results = new ArrayList<>();
        String query = "SELECT h.hotel_name, h.location, " +
                      "COUNT(r.room_id) AS room_count, " +
                      "AVG(r.price_per_night) AS avg_price " +
                      "FROM hotels h " +
                      "INNER JOIN rooms r ON h.hotel_id = r.hotel_id " +
                      "GROUP BY h.hotel_id, h.hotel_name, h.location " +
                      "HAVING COUNT(r.room_id) > 3 " +
                      "ORDER BY room_count DESC";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {
            
            while (rs.next()) {
                Map<String, Object> row = new HashMap<>();
                row.put("hotel_name", rs.getString("hotel_name"));
                row.put("location", rs.getString("location"));
                row.put("room_count", rs.getInt("room_count"));
                row.put("avg_price", rs.getDouble("avg_price"));
                results.add(row);
            }
        } catch (SQLException e) {
            System.err.println("Error in getLargeHotels: " + e.getMessage());
        }
        return results;
    }*/

    // UNUSED - Not used anywhere
    /*
     * Query 5: Subquery - Get premium rooms (above average price)
     * Used in: Room search/filter for premium options
     */
    /*public List<Map<String, Object>> getPremiumRooms() {
        List<Map<String, Object>> results = new ArrayList<>();
        String query = "SELECT r.room_id, h.hotel_name, r.room_number, " +
                      "r.room_type, r.price_per_night, " +
                      "(SELECT AVG(price_per_night) FROM rooms) AS overall_avg_price " +
                      "FROM rooms r " +
                      "INNER JOIN hotels h ON r.hotel_id = h.hotel_id " +
                      "WHERE r.price_per_night > (SELECT AVG(price_per_night) FROM rooms) " +
                      "ORDER BY r.price_per_night DESC";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {
            
            while (rs.next()) {
                Map<String, Object> row = new HashMap<>();
                row.put("room_id", rs.getInt("room_id"));
                row.put("hotel_name", rs.getString("hotel_name"));
                row.put("room_number", rs.getString("room_number"));
                row.put("room_type", rs.getString("room_type"));
                row.put("price_per_night", rs.getDouble("price_per_night"));
                row.put("overall_avg_price", rs.getDouble("overall_avg_price"));
                results.add(row);
            }
        } catch (SQLException e) {
            System.err.println("Error in getPremiumRooms: " + e.getMessage());
        }
        return results;
    }*/

    // UNUSED - Not used anywhere
    /*
     * Function: get_room_count_by_hotel
     * Returns the actual room count for a hotel using the stored function
     * Used in: Hotel details, validation before deletion
     */
    /*public int getRoomCountByHotel(int hotelId) {
        String query = "SELECT get_room_count_by_hotel(?) AS room_count";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setInt(1, hotelId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getInt("room_count");
            }
        } catch (SQLException e) {
            System.err.println("Error calling get_room_count_by_hotel: " + e.getMessage());
        }
        return 0;
    }*/

    // UNUSED - Not used anywhere
    /*
     * Search hotels by name or location
     * Enhanced with function to show actual room count
     */
    /*public List<Map<String, Object>> searchHotelsWithRoomCount(String searchTerm) {
        List<Map<String, Object>> results = new ArrayList<>();
        String query = "SELECT hotel_id, hotel_name, location, contact, total_rooms, " +
                      "get_room_count_by_hotel(hotel_id) AS actual_rooms, image_path " +
                      "FROM hotels " +
                      "WHERE hotel_name LIKE ? OR location LIKE ? " +
                      "ORDER BY hotel_name";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            String searchPattern = "%" + searchTerm + "%";
            stmt.setString(1, searchPattern);
            stmt.setString(2, searchPattern);
            
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                Map<String, Object> row = new HashMap<>();
                row.put("hotel_id", rs.getInt("hotel_id"));
                row.put("hotel_name", rs.getString("hotel_name"));
                row.put("location", rs.getString("location"));
                row.put("contact", rs.getString("contact"));
                row.put("total_rooms", rs.getInt("total_rooms"));
                row.put("actual_rooms", rs.getInt("actual_rooms"));
                row.put("image_path", rs.getString("image_path"));
                results.add(row);
            }
        } catch (SQLException e) {
            System.err.println("Error in searchHotelsWithRoomCount: " + e.getMessage());
        }
        return results;
    }*/

}