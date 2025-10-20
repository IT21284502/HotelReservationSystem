<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="org.example.database.DatabaseManager" %>
<%@ page import="org.example.model.Tourist" %>
<%@ page import="org.example.model.Admin" %>
<%@ page import="org.example.model.Room" %>
<%@ page import="org.example.model.Hotel" %>
<%
    Admin admin = (Admin) session.getAttribute("admin");
    if (admin == null || !"MAIN".equals(admin.getAdminType())) {
        response.sendRedirect("index.jsp");
        return;
    }
    
    String roomId = request.getParameter("id");
    if (roomId == null) {
        roomId = request.getParameter("roomId");
    }
    if (roomId == null) {
        response.sendRedirect("rooms-list.jsp");
        return;
    }
    
    DatabaseManager dbManager = DatabaseManager.getInstance();
    Room room = dbManager.getRoomById(roomId);
    if (room == null) {
        response.sendRedirect("rooms-list.jsp");
        return;
    }
    
    Hotel hotel = dbManager.getHotelById(room.getHotelId());
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Room Details - IslandStay Hotel</title>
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
            max-width: 800px;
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
        .btn-secondary {
            background-color: #95a5a6;
            color: white;
        }
        .btn-secondary:hover {
            background-color: #7f8c8d;
        }
        .room-details-card {
            background: white;
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            padding: 2rem;
            margin-bottom: 2rem;
        }
        .room-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 2rem;
            padding-bottom: 1rem;
            border-bottom: 2px solid #ecf0f1;
        }
        .room-title {
            font-size: 2rem;
            font-weight: bold;
            color: #2c3e50;
            margin: 0;
        }
        .room-id {
            font-size: 1rem;
            color: #7f8c8d;
            background-color: #ecf0f1;
            padding: 0.5rem 1rem;
            border-radius: 4px;
        }
        .detail-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 1.5rem;
        }
        .detail-item {
            padding: 1rem;
            background-color: #f8f9fa;
            border-radius: 6px;
            border-left: 4px solid #3498db;
        }
        .detail-label {
            font-weight: bold;
            color: #2c3e50;
            margin-bottom: 0.5rem;
            font-size: 0.9rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        .detail-value {
            color: #555;
            font-size: 1.1rem;
        }
        .actions {
            display: flex;
            gap: 1rem;
            margin-top: 2rem;
        }
        .back-link {
            color: #3498db;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            margin-bottom: 1rem;
        }
        .back-link:hover {
            text-decoration: underline;
        }
        .room-image-large {
            width: 100%;
            height: 300px;
            object-fit: cover;
            border-radius: 8px;
            margin-bottom: 2rem;
        }
        .availability-badge {
            padding: 0.25rem 0.75rem;
            border-radius: 4px;
            font-size: 0.9rem;
            font-weight: bold;
        }
        .availability-available {
            background-color: #d4edda;
            color: #155724;
        }
        .availability-booked {
            background-color: #f8d7da;
            color: #721c24;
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
        <a href="rooms-list.jsp" class="back-link">← Back to Rooms</a>
        
        <div class="page-header">
            <h2>Room Details</h2>
        </div>
        
        <div class="room-details-card">
            <% if (room.getImagePath() != null && !room.getImagePath().isEmpty()) { %>
                <img src="<%= room.getImagePath() %>" alt="<%= room.getRoomNumber() %>" class="room-image-large">
            <% } else { %>
                <div class="room-image-large" style="background-color: #f8f9fa; display: flex; align-items: center; justify-content: center; color: #6c757d;">
                    No Image Available
                </div>
            <% } %>
            <div class="room-header">
                <h1 class="room-title">Room <%= room.getRoomNumber() %></h1>
                <span class="room-id">ID: <%= room.getRoomId() %></span>
            </div>
            
            <div class="detail-grid">
                <div class="detail-item">
                    <div class="detail-label">Room Number</div>
                    <div class="detail-value"><%= room.getRoomNumber() %></div>
                </div>
                
                <div class="detail-item">
                    <div class="detail-label">Room ID</div>
                    <div class="detail-value"><%= room.getRoomId() %></div>
                </div>
                
                <div class="detail-item">
                    <div class="detail-label">Hotel</div>
                    <div class="detail-value"><%= hotel != null ? hotel.getName() : "Unknown Hotel" %></div>
                </div>
                
                <div class="detail-item">
                    <div class="detail-label">Room Type</div>
                    <div class="detail-value"><%= room.getType() %></div>
                </div>
                
                <div class="detail-item">
                    <div class="detail-label">Price per Night</div>
                    <div class="detail-value" style="color: #27ae60; font-weight: bold;">$<%= String.format("%.2f", room.getPrice()) %></div>
                </div>
                
                <div class="detail-item">
                    <div class="detail-label">Availability</div>
                    <div class="detail-value">
                        <span class="availability-badge <%= "Available".equals(room.getAvailability()) ? "availability-available" : "availability-booked" %>">
                            <%= room.getAvailability() %>
                        </span>
                    </div>
                </div>
                
                <div class="detail-item" style="grid-column: 1 / -1;">
                    <div class="detail-label">Amenities</div>
                    <div class="detail-value"><%= room.getFacilities() != null ? room.getFacilities() : "Standard amenities" %></div>
                </div>
            </div>
            
            <div class="actions">
                <a href="room-edit.jsp?id=<%= room.getRoomId() %>" class="btn btn-primary">Edit Room</a>
                <a href="rooms-list.jsp" class="btn btn-secondary">Back to List</a>
            </div>
        </div>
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