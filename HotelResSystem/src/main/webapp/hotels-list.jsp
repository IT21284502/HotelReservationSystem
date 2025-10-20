<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="org.example.model.Admin" %>
<%@ page import="org.example.model.Hotel" %>
<%@ page import="org.example.database.DatabaseManager" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Map" %>
<%
    Admin admin = (Admin) session.getAttribute("admin");
    if (admin == null || !"MAIN".equals(admin.getAdminType())) {
        response.sendRedirect("index.jsp");
        return;
    }
    
    DatabaseManager dbManager = DatabaseManager.getInstance();
    
    // Get filter parameters
    String searchName = request.getParameter("searchName");
    String searchLocation = request.getParameter("searchLocation");
    String minRoomsStr = request.getParameter("minRooms");
    String maxRoomsStr = request.getParameter("maxRooms");
    
    // Query 3: Aggregation - Get hotel statistics (COUNT, MIN, MAX, AVG)
    // This runs automatically to show price ranges and room counts
    List<Map<String, Object>> hotelStats = dbManager.getHotelStatistics();
    
    // Query 1: Simple SELECT - Get all hotels
    List<Hotel> allHotels = dbManager.getAllHotels();
    List<Hotel> hotels = new java.util.ArrayList<>();
    
    int minRooms = 0;
    int maxRooms = Integer.MAX_VALUE;
    
    try {
        if (minRoomsStr != null && !minRoomsStr.isEmpty()) {
            minRooms = Integer.parseInt(minRoomsStr);
        }
        if (maxRoomsStr != null && !maxRoomsStr.isEmpty()) {
            maxRooms = Integer.parseInt(maxRoomsStr);
        }
    } catch (NumberFormatException e) {
        // Invalid number format, use defaults
    }
    
    for (Hotel hotel : allHotels) {
        boolean matches = true;
        
        // Filter by name
        if (searchName != null && !searchName.isEmpty()) {
            if (!hotel.getName().toLowerCase().contains(searchName.toLowerCase())) {
                matches = false;
            }
        }
        
        // Filter by location
        if (searchLocation != null && !searchLocation.isEmpty()) {
            if (!hotel.getLocation().toLowerCase().contains(searchLocation.toLowerCase())) {
                matches = false;
            }
        }
        
        // Filter by room count range
        if (hotel.getTotalRooms() < minRooms || hotel.getTotalRooms() > maxRooms) {
            matches = false;
        }
        
        if (matches) {
            hotels.add(hotel);
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Hotels - IslandStay Hotel</title>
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
        .hotels-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
            gap: 1.5rem;
        }
        .hotel-card {
            background: white;
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            padding: 1.5rem;
            transition: transform 0.2s;
            overflow: hidden;
        }
        .hotel-card:hover {
            transform: translateY(-2px);
        }
        .hotel-image {
            width: 100%;
            height: 200px;
            object-fit: cover;
            border-radius: 6px;
            margin-bottom: 1rem;
        }
        .hotel-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 1rem;
        }
        .hotel-name {
            font-size: 1.2rem;
            font-weight: bold;
            color: #2c3e50;
            margin: 0;
        }
        .hotel-id {
            font-size: 0.9rem;
            color: #7f8c8d;
            background-color: #ecf0f1;
            padding: 0.25rem 0.5rem;
            border-radius: 4px;
        }
        .hotel-details {
            margin-bottom: 1rem;
        }
        .hotel-detail {
            margin-bottom: 0.5rem;
            color: #555;
        }
        .hotel-detail strong {
            color: #2c3e50;
        }
        .hotel-actions {
            display: flex;
            gap: 0.5rem;
        }
        .hotel-actions .btn {
            padding: 0.5rem 1rem;
            font-size: 0.9rem;
        }
        .empty-state {
            text-align: center;
            padding: 3rem;
            color: #7f8c8d;
        }
        .empty-state h3 {
            margin-bottom: 1rem;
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
        .search-field input {
            padding: 0.75rem;
            border: 1px solid #ddd;
            border-radius: 4px;
            font-size: 0.9rem;
        }
        .search-field input:focus {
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
            <h2>Hotel Management</h2>
            <a href="hotel-edit.jsp" class="btn btn-primary">+ Add New Hotel</a>
        </div>
        
        <!-- Search Form -->
        <div class="search-section">
            <form method="get" class="search-form">
                <div class="search-row">
                    <div class="search-field">
                        <label for="searchName">Hotel Name:</label>
                        <input type="text" id="searchName" name="searchName" 
                               value="<%= request.getParameter("searchName") != null ? request.getParameter("searchName") : "" %>" 
                               placeholder="Search by hotel name">
                    </div>
                    <div class="search-field">
                        <label for="searchLocation">Location:</label>
                        <input type="text" id="searchLocation" name="searchLocation" 
                               value="<%= request.getParameter("searchLocation") != null ? request.getParameter("searchLocation") : "" %>" 
                               placeholder="Search by city/location">
                    </div>
                </div>
                <div class="search-row">
                    <div class="search-field">
                        <label for="minRooms">Min Rooms:</label>
                        <input type="number" id="minRooms" name="minRooms" min="0"
                               value="<%= request.getParameter("minRooms") != null ? request.getParameter("minRooms") : "" %>" 
                               placeholder="Minimum rooms">
                    </div>
                    <div class="search-field">
                        <label for="maxRooms">Max Rooms:</label>
                        <input type="number" id="maxRooms" name="maxRooms" min="0"
                               value="<%= request.getParameter("maxRooms") != null ? request.getParameter("maxRooms") : "" %>" 
                               placeholder="Maximum rooms">
                    </div>
                    <div class="search-actions">
                        <button type="submit" class="btn btn-primary">Search</button>
                        <a href="hotels-list.jsp" class="btn btn-secondary">Clear</a>
                    </div>
                </div>
            </form>
        </div>
        
        <!-- Hotel Statistics - Uses Aggregation Query behind the scenes -->
        <% if (hotelStats != null && !hotelStats.isEmpty() && !hotels.isEmpty()) { %>
            <div class="search-section" style="background: #f8f9fa; border-left: 4px solid #007bff;">
                <h3 style="color: #333; margin-bottom: 1rem;">Hotel Overview</h3>
                <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); gap: 1rem;">
                    <% for (Map<String, Object> stat : hotelStats) { %>
                        <div style="background: white; padding: 1rem; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.1);">
                            <strong style="color: #1976d2;"><%= stat.get("hotel_name") %></strong>
                            <div style="font-size: 0.9rem; color: #666; margin-top: 0.5rem;">
                                <div>📍 <%= stat.get("location") %></div>
                                <div>🏠 <%= stat.get("total_rooms") %> Rooms</div>
                                <div>💰 $<%= String.format("%.0f", stat.get("cheapest_room")) %> - $<%= String.format("%.0f", stat.get("most_expensive_room")) %></div>
                                <div style="color: #28a745; font-weight: bold;">Average: $<%= String.format("%.2f", stat.get("average_price")) %>/night</div>
                            </div>
                        </div>
                    <% } %>
                </div>
            </div>
        <% } %>
        
        <% if (hotels.isEmpty()) { %>
            <div class="empty-state">
                <h3>No Hotels Found</h3>
                <p>Start by adding your first hotel to the system.</p>
                <a href="hotel-edit.jsp" class="btn btn-primary">Add Hotel</a>
            </div>
        <% } else { %>
            <div class="hotels-grid">
                <% for (Hotel hotel : hotels) { %>
                    <div class="hotel-card">
                        <% if (hotel.getImagePath() != null && !hotel.getImagePath().isEmpty()) { %>
                            <img src="<%= hotel.getImagePath() %>" alt="<%= hotel.getName() %>" class="hotel-image">
                        <% } else { %>
                            <div class="hotel-image" style="background-color: #f8f9fa; display: flex; align-items: center; justify-content: center; color: #6c757d;">
                                No Image
                            </div>
                        <% } %>
                        <div class="hotel-header">
                            <h3 class="hotel-name"><%= hotel.getName() %></h3>
                            <span class="hotel-id"><%= hotel.getHotelId() %></span>
                        </div>
                        
                        <div class="hotel-details">
                            <div class="hotel-detail">
                                <strong>Location:</strong> <%= hotel.getLocation() %>
                            </div>
                            <div class="hotel-detail">
                                <strong>Contact:</strong> <%= hotel.getContact() %>
                            </div>
                            <div class="hotel-detail">
                                <strong>Total Rooms:</strong> <%= hotel.getTotalRooms() %>
                            </div>
                        </div>
                        
                        <div class="hotel-actions">
                            <a href="hotel-details.jsp?id=<%= hotel.getHotelId() %>" class="btn btn-success">View</a>
                            <a href="hotel-edit.jsp?id=<%= hotel.getHotelId() %>" class="btn btn-primary">Edit</a>
                            <a href="hotel-delete.jsp?id=<%= hotel.getHotelId() %>" class="btn btn-danger" 
                               onclick="return confirm('Are you sure you want to delete this hotel?')">Delete</a>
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
