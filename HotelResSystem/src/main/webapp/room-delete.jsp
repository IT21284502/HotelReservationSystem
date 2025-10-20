<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="org.example.model.Admin" %>
<%@ page import="org.example.model.Room" %>
<%@ page import="org.example.database.DatabaseManager" %>
<%
    Admin admin = (Admin) session.getAttribute("admin");
    if (admin == null || !"MAIN".equals(admin.getAdminType())) {
        response.sendRedirect("index.jsp");
        return;
    }
    
    String roomId = request.getParameter("id");
    if (roomId == null || roomId.isEmpty()) {
        response.sendRedirect("rooms-list.jsp");
        return;
    }
    
    DatabaseManager dbManager = DatabaseManager.getInstance();
    Room room = dbManager.getRoomById(roomId);
    
    if (room == null) {
        response.sendRedirect("rooms-list.jsp");
        return;
    }
    
    // Handle deletion
    if ("POST".equals(request.getMethod())) {
        dbManager.deleteRoom(roomId);
        response.sendRedirect("rooms-list.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Delete Room - IslandStay Hotel</title>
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
            max-width: 600px;
            margin: 2rem auto;
            padding: 0 2rem;
        }
        .warning-card {
            background: white;
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            padding: 2rem;
            text-align: center;
        }
        .warning-icon {
            font-size: 4rem;
            color: #e74c3c;
            margin-bottom: 1rem;
        }
        .warning-title {
            color: #e74c3c;
            font-size: 1.5rem;
            margin-bottom: 1rem;
        }
        .warning-message {
            color: #555;
            margin-bottom: 2rem;
            line-height: 1.6;
        }
        .room-info {
            background-color: #f8f9fa;
            padding: 1rem;
            border-radius: 6px;
            margin-bottom: 2rem;
            text-align: left;
        }
        .room-info h3 {
            margin-top: 0;
            color: #2c3e50;
        }
        .btn {
            padding: 0.75rem 1.5rem;
            border: none;
            border-radius: 4px;
            font-size: 1rem;
            cursor: pointer;
            text-decoration: none;
            display: inline-block;
            margin: 0 0.5rem;
        }
        .btn-danger {
            background-color: #e74c3c;
            color: white;
        }
        .btn-danger:hover {
            background-color: #c0392b;
        }
        .btn-secondary {
            background-color: #95a5a6;
            color: white;
        }
        .btn-secondary:hover {
            background-color: #7f8c8d;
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
        
        <div class="warning-card">
            <div class="warning-icon">⚠️</div>
            <h2 class="warning-title">Delete Room</h2>
            <p class="warning-message">
                Are you sure you want to delete this room? This action cannot be undone.
            </p>
            
            <div class="room-info">
                <h3>Room Information:</h3>
                <p><strong>Room Number:</strong> <%= room.getRoomNumber() %></p>
                <p><strong>Room ID:</strong> <%= room.getRoomId() %></p>
                <p><strong>Hotel:</strong> <%= dbManager.getHotelNameById(room.getHotelId()) %></p>
                <p><strong>Type:</strong> <%= room.getType() %></p>
                <p><strong>Price:</strong> $<%= String.format("%.2f", room.getPrice()) %></p>
                <p><strong>Availability:</strong> <%= room.getAvailability() %></p>
                <p><strong>Facilities:</strong> <%= room.getFacilities() %></p>
            </div>
            
            <form method="post" style="display: inline;">
                <button type="submit" class="btn btn-danger">Yes, Delete Room</button>
            </form>
            <a href="rooms-list.jsp" class="btn btn-secondary">Cancel</a>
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
