<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="org.example.model.Admin" %>
<%@ page import="org.example.model.Room" %>
<%@ page import="org.example.database.DatabaseManager" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Map" %>
<%
    Admin admin = (Admin) session.getAttribute("admin");
    if (admin == null || (!"MAIN".equals(admin.getAdminType()) && !"STAFF".equals(admin.getAdminType()))) {
        response.sendRedirect("index.jsp");
        return;
    }
    
    DatabaseManager dbManager = DatabaseManager.getInstance();
    
    // Get filter parameters
    String searchRoomNumber = request.getParameter("searchRoomNumber");
    String searchHotel = request.getParameter("searchHotel");
    String searchType = request.getParameter("searchType");
    String searchAvailability = request.getParameter("searchAvailability");
    String minPriceStr = request.getParameter("minPrice");
    String maxPriceStr = request.getParameter("maxPrice");
    String showPremium = request.getParameter("showPremium");
    
    // Query 2: JOIN - Get rooms with hotel information (used when hotel filter is applied)
    List<Map<String, Object>> roomsWithHotelInfo = dbManager.getRoomsWithHotelInfo();
    
    // Query 5: Subquery - Get average room price for comparison
    // Used to show "Best Value" badges on rooms below average
    double systemAvgPrice = dbManager.getAverageRoomPrice();
    
    // Default: Simple SELECT
    List<Room> allRooms = dbManager.getAllRooms();
    List<Room> rooms = new java.util.ArrayList<>();
    
    double minPrice = 0;
    double maxPrice = Double.MAX_VALUE;
    
    try {
        if (minPriceStr != null && !minPriceStr.isEmpty()) {
            minPrice = Double.parseDouble(minPriceStr);
        }
        if (maxPriceStr != null && !maxPriceStr.isEmpty()) {
            maxPrice = Double.parseDouble(maxPriceStr);
        }
    } catch (NumberFormatException e) {
        // Invalid number format, use defaults
    }
    
    // Normal filtering for all rooms
    for (Room room : allRooms) {
        boolean matches = true;
        
        // Filter by room number
        if (searchRoomNumber != null && !searchRoomNumber.isEmpty()) {
            if (!room.getRoomNumber().toLowerCase().contains(searchRoomNumber.toLowerCase())) {
                matches = false;
            }
        }
        
        // Filter by hotel name
        if (searchHotel != null && !searchHotel.isEmpty()) {
            String hotelName = dbManager.getHotelNameById(room.getHotelId());
            if (hotelName == null || !hotelName.toLowerCase().contains(searchHotel.toLowerCase())) {
                matches = false;
            }
        }
        
        // Filter by room type
        if (searchType != null && !searchType.isEmpty()) {
            if (!room.getType().toLowerCase().contains(searchType.toLowerCase())) {
                matches = false;
            }
        }
        
        // Filter by availability
        if (searchAvailability != null && !searchAvailability.isEmpty()) {
            if (!room.getAvailability().toLowerCase().contains(searchAvailability.toLowerCase())) {
                matches = false;
            }
        }
        
        // Filter by price range
        if (room.getPrice() < minPrice || room.getPrice() > maxPrice) {
            matches = false;
        }
        
        if (matches) {
            rooms.add(room);
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Rooms - IslandStay Hotel</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background-color: #f5f5f5;
            margin: 0;
            padding: 0;
        }
        .header {
            background-color: #2c3e50;
            color: white;
            padding: 1rem 2rem;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .header h1 {
            margin: 0;
            font-size: 1.8rem;
        }
        .nav-links {
            display: flex;
            gap: 1rem;
        }
        .nav-links a {
            color: white;
            text-decoration: none;
            padding: 0.5rem 1rem;
            border-radius: 4px;
        }
        .nav-links a:hover {
            background-color: rgba(255,255,255,0.1);
        }
        .container {
            max-width: 1200px;
            margin: 2rem auto;
            padding: 0 2rem;
        }
        .page-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 2rem;
        }
        .page-header h2 {
            color: #2c3e50;
            margin: 0;
        }
        .btn {
            padding: 0.75rem 1.5rem;
            border: none;
            border-radius: 4px;
            font-size: 1rem;
            cursor: pointer;
            text-decoration: none;
            display: inline-block;
        }
        .btn-primary {
            background-color: #3498db;
            color: white;
        }
        .btn-primary:hover {
            background-color: #2980b9;
        }
        .btn-danger {
            background-color: #e74c3c;
            color: white;
        }
        .btn-danger:hover {
            background-color: #c0392b;
        }
        .btn-success {
            background-color: #27ae60;
            color: white;
        }
        .btn-success:hover {
            background-color: #229954;
        }
        .rooms-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
            gap: 1.5rem;
        }
        .room-card {
            background: white;
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            padding: 1.5rem;
            transition: transform 0.2s;
            overflow: hidden;
        }
        .room-card:hover {
            transform: translateY(-2px);
        }
        .room-image {
            width: 100%;
            height: 180px;
            object-fit: cover;
            border-radius: 6px;
            margin-bottom: 1rem;
        }
        .room-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 1rem;
        }
        .room-number {
            font-size: 1.2rem;
            font-weight: bold;
            color: #2c3e50;
            margin: 0;
        }
        .room-id {
            font-size: 0.9rem;
            color: #7f8c8d;
            background-color: #ecf0f1;
            padding: 0.25rem 0.5rem;
            border-radius: 4px;
        }
        .room-details {
            margin-bottom: 1rem;
        }
        .room-detail {
            margin-bottom: 0.5rem;
            color: #555;
        }
        .room-detail strong {
            color: #2c3e50;
        }
        .room-actions {
            display: flex;
            gap: 0.5rem;
        }
        .room-actions .btn {
            padding: 0.5rem 1rem;
            font-size: 0.9rem;
        }
        .availability-badge {
            padding: 0.25rem 0.5rem;
            border-radius: 4px;
            font-size: 0.8rem;
            font-weight: bold;
            text-transform: uppercase;
        }
        .availability-available {
            background-color: #d4edda;
            color: #155724;
        }
        .availability-booked {
            background-color: #f8d7da;
            color: #721c24;
        }
        .empty-state {
            text-align: center;
            padding: 3rem;
            color: #7f8c8d;
        }
        .empty-state h3 {
            margin-bottom: 1rem;
        }
        .price {
            font-size: 1.1rem;
            font-weight: bold;
            color: #27ae60;
        }
        .search-section {
            background: white;
            padding: 1.5rem;
            border-radius: 8px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
            margin-bottom: 2rem;
        }
        .search-form {
            display: flex;
            flex-direction: column;
            gap: 1rem;
        }
        .search-row {
            display: flex;
            gap: 1rem;
            align-items: end;
        }
        .search-field {
            flex: 1;
            display: flex;
            flex-direction: column;
        }
        .search-field label {
            font-weight: bold;
            color: #2c3e50;
            margin-bottom: 0.5rem;
            font-size: 0.9rem;
        }
        .search-field input,
        .search-field select {
            padding: 0.75rem;
            border: 1px solid #ddd;
            border-radius: 4px;
            font-size: 0.9rem;
        }
        .search-field input:focus,
        .search-field select:focus {
            outline: none;
            border-color: #3498db;
            box-shadow: 0 0 0 2px rgba(52, 152, 219, 0.2);
        }
        .search-actions {
            display: flex;
            gap: 0.5rem;
            align-items: end;
        }
        .search-actions .btn {
            padding: 0.75rem 1.5rem;
            font-size: 0.9rem;
        }
        .btn-secondary {
            background-color: #95a5a6;
            color: white;
        }
        .btn-secondary:hover {
            background-color: #7f8c8d;
        }
    </style>
</head>
<body>
    <div class="header">
        <h1>IslandStay Hotel</h1>
        <div class="nav-links">
            <a href="main-admin-dashboard.jsp">Dashboard</a>
            <a href="hotels-list.jsp">Hotels</a>
            <a href="rooms-list.jsp">Rooms</a>
            <a href="#" onclick="logout()">Logout</a>
        </div>
    </div>

    <div class="container">
        <div class="page-header">
            <% if ("STAFF".equals(admin.getAdminType())) { %>
                <h2>Room Availability</h2>
                <span style="color: #7f8c8d; font-style: italic;">Staff Admin - View Only</span>
            <% } else { %>
                <h2>Room Management</h2>
                <a href="room-edit.jsp" class="btn btn-primary">+ Add New Room</a>
            <% } %>
        </div>
        
        <div class="search-section">
            <form method="get" class="search-form">
                <div class="search-row">
                    <div class="search-field">
                        <label for="searchRoomNumber">Room Number:</label>
                        <input type="text" id="searchRoomNumber" name="searchRoomNumber" 
                               value="<%= request.getParameter("searchRoomNumber") != null ? request.getParameter("searchRoomNumber") : "" %>" 
                               placeholder="Search by room number">
                    </div>
                    <div class="search-field">
                        <label for="searchHotel">Hotel:</label>
                        <input type="text" id="searchHotel" name="searchHotel" 
                               value="<%= request.getParameter("searchHotel") != null ? request.getParameter("searchHotel") : "" %>" 
                               placeholder="Search by hotel name">
                    </div>
                    <div class="search-field">
                        <label for="searchType">Room Type:</label>
                        <select id="searchType" name="searchType">
                            <option value="">All Types</option>
                            <option value="Standard" <%= "Standard".equals(request.getParameter("searchType")) ? "selected" : "" %>>Standard Room</option>
                            <option value="Deluxe" <%= "Deluxe".equals(request.getParameter("searchType")) ? "selected" : "" %>>Deluxe Room</option>
                            <option value="Executive" <%= "Executive".equals(request.getParameter("searchType")) ? "selected" : "" %>>Executive Room</option>
                            <option value="Suite" <%= "Suite".equals(request.getParameter("searchType")) ? "selected" : "" %>>Suite</option>
                            <option value="Presidential Suite" <%= "Presidential Suite".equals(request.getParameter("searchType")) ? "selected" : "" %>>Presidential Suite</option>
                            <option value="Family Room" <%= "Family Room".equals(request.getParameter("searchType")) ? "selected" : "" %>>Family Room</option>
                            <option value="Junior Suite" <%= "Junior Suite".equals(request.getParameter("searchType")) ? "selected" : "" %>>Junior Suite</option>
                            <option value="Ocean View" <%= "Ocean View".equals(request.getParameter("searchType")) ? "selected" : "" %>>Ocean View Room</option>
                            <option value="Garden View" <%= "Garden View".equals(request.getParameter("searchType")) ? "selected" : "" %>>Garden View Room</option>
                            <option value="Penthouse" <%= "Penthouse".equals(request.getParameter("searchType")) ? "selected" : "" %>>Penthouse</option>
                        </select>
                    </div>
                </div>
                <div class="search-row">
                    <div class="search-field">
                        <label for="searchAvailability">Availability:</label>
                        <select id="searchAvailability" name="searchAvailability">
                            <option value="">All</option>
                            <option value="Available" <%= (request.getParameter("searchAvailability") != null && "Available".equals(request.getParameter("searchAvailability"))) ? "selected" : "" %>>Available</option>
                            <option value="Booked" <%= (request.getParameter("searchAvailability") != null && "Booked".equals(request.getParameter("searchAvailability"))) ? "selected" : "" %>>Booked</option>
                        </select>
                    </div>
                    <div class="search-field">
                        <label for="minPrice">Min Price ($):</label>
                        <input type="number" id="minPrice" name="minPrice" step="0.01" min="0"
                               value="<%= request.getParameter("minPrice") != null ? request.getParameter("minPrice") : "" %>" 
                               placeholder="Minimum price">
                    </div>
                    <div class="search-field">
                        <label for="maxPrice">Max Price ($):</label>
                        <input type="number" id="maxPrice" name="maxPrice" step="0.01" min="0"
                               value="<%= request.getParameter("maxPrice") != null ? request.getParameter("maxPrice") : "" %>" 
                               placeholder="Maximum price">
                    </div>
                    <div class="search-actions">
                        <button type="submit" class="btn btn-primary">Search</button>
                        <a href="rooms-list.jsp" class="btn btn-secondary">Clear</a>
                    </div>
                </div>
            </form>
        </div>
        
        <% if (searchHotel != null && !searchHotel.isEmpty() && roomsWithHotelInfo != null && !roomsWithHotelInfo.isEmpty()) { %>
            <div class="search-section" style="background: #f8f9fa; border-left: 4px solid #007bff;">
                <h3 style="color: #333; margin-bottom: 1rem;">Room Details</h3>
                <table style="width: 100%; border-collapse: collapse;">
                    <thead>
                        <tr style="background: #f5f5f5;">
                            <th style="padding: 0.75rem; text-align: left;">Hotel Name</th>
                            <th style="padding: 0.75rem; text-align: left;">Location</th>
                            <th style="padding: 0.75rem; text-align: center;">Room #</th>
                            <th style="padding: 0.75rem; text-align: center;">Type</th>
                            <th style="padding: 0.75rem; text-align: right;">Price/Night</th>
                            <th style="padding: 0.75rem; text-align: center;">Status</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Map<String, Object> room : roomsWithHotelInfo) { %>
                            <tr style="border-bottom: 1px solid #eee;">
                                <td style="padding: 0.75rem;"><strong><%= room.get("hotel_name") %></strong></td>
                                <td style="padding: 0.75rem;"><%= room.get("location") %></td>
                                <td style="padding: 0.75rem; text-align: center;"><%= room.get("room_number") %></td>
                                <td style="padding: 0.75rem; text-align: center;"><%= room.get("room_type") %></td>
                                <td style="padding: 0.75rem; text-align: right; color: #4caf50; font-weight: bold;">$<%= String.format("%.2f", room.get("price_per_night")) %></td>
                                <td style="padding: 0.75rem; text-align: center;">
                                    <span style="padding: 0.25rem 0.75rem; border-radius: 12px; font-size: 0.85rem; 
                                          background: <%= "Available".equals(room.get("availability")) ? "#e8f5e9" : "#ffebee" %>;
                                          color: <%= "Available".equals(room.get("availability")) ? "#2e7d32" : "#c62828" %>;">
                                        <%= room.get("availability") %>
                                    </span>
                                </td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        <% } %>
        
            <% if (rooms.isEmpty()) { %>
                <div class="empty-state">
                    <h3>No Rooms Found</h3>
                    <p>Try adjusting your search filters.</p>
                    <a href="rooms-list.jsp" class="btn btn-primary">View All Rooms</a>
                </div>
            <% } else { %>
            <div class="rooms-grid">
                <% for (Room room : rooms) { %>
                    <div class="room-card">
                        <% if (room.getImagePath() != null && !room.getImagePath().isEmpty()) { %>
                            <img src="<%= room.getImagePath() %>" alt="Room <%= room.getRoomNumber() %>" class="room-image">
                        <% } else { %>
                            <div class="room-image" style="background-color: #f8f9fa; display: flex; align-items: center; justify-content: center; color: #6c757d;">
                                No Image
                            </div>
                        <% } %>
                        <div class="room-header">
                            <h3 class="room-number">Room <%= room.getRoomNumber() %></h3>
                            <span class="room-id"><%= room.getRoomId() %></span>
                        </div>
                        
                        <div class="room-details">
                            <div class="room-detail">
                                <strong>Hotel:</strong> <%= dbManager.getHotelNameById(room.getHotelId()) %>
                            </div>
                            <div class="room-detail">
                                <strong>Type:</strong> <%= room.getType() %>
                            </div>
                            <div class="room-detail">
                                <strong>Price:</strong> <span class="price">$<%= String.format("%.2f", room.getPrice()) %></span>/night
                                <% 
                                // Subquery: Show "Best Value" for rooms at 45% or less of average price
                                if (systemAvgPrice > 0) {
                                    double threshold = systemAvgPrice * 0.45;
                                    if (room.getPrice() <= threshold) { 
                                        double savings = systemAvgPrice - room.getPrice();
                                %>
                                        <span style="background: #4caf50; color: white; padding: 0.2rem 0.6rem; border-radius: 12px; font-size: 0.75rem; margin-left: 0.5rem; font-weight: bold;">
                                            ⭐ Best Value
                                        </span>
                                        <div style="font-size: 0.8rem; color: #4caf50; margin-top: 0.25rem;">
                                            Save $<%= String.format("%.0f", savings) %> vs avg ($<%= String.format("%.0f", systemAvgPrice) %>)
                                        </div>
                                    <% } else { %>
                                        <small style="color: #999; display: block; margin-top: 0.25rem;">
                                            Avg: $<%= String.format("%.0f", systemAvgPrice) %>
                                        </small>
                                    <% } 
                                } %>
                            </div>
                            <div class="room-detail">
                                <strong>Facilities:</strong> <%= room.getFacilities() %>
                            </div>
                            <div class="room-detail">
                                <strong>Availability:</strong> 
                                <span class="availability-badge <%= "Available".equals(room.getAvailability()) ? "availability-available" : "availability-booked" %>">
                                    <%= room.getAvailability() %>
                                </span>
                            </div>
                        </div>
                        
                        <div class="room-actions">
                            <a href="room-details.jsp?id=<%= room.getRoomId() %>" class="btn btn-success">View</a>
                            <% if ("MAIN".equals(admin.getAdminType())) { %>
                                <a href="room-edit.jsp?id=<%= room.getRoomId() %>" class="btn btn-primary">Edit</a>
                                <a href="room-delete.jsp?id=<%= room.getRoomId() %>" class="btn btn-danger" 
                                   onclick="return confirm('Are you sure you want to delete this room?')">Delete</a>
                            <% } %>
                        </div>
                    </div>
                <% } %>
            </div>
            <% } %>
    </div>

    <form id="logoutForm" action="logout.jsp" method="post" style="display: none;">
    </form>

    <script>
        function logout() {
            if (confirm('Are you sure you want to logout?')) {
                document.getElementById('logoutForm').submit();
            }
        }
    </script>
</body>
</html>
