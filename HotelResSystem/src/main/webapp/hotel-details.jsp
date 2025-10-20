<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="org.example.model.Admin" %>
<%@ page import="org.example.model.Hotel" %>
<%@ page import="org.example.database.DatabaseManager" %>
<%
    Admin admin = (Admin) session.getAttribute("admin");
    if (admin == null || !"MAIN".equals(admin.getAdminType())) {
        response.sendRedirect("index.jsp");
        return;
    }
    
    String hotelId = request.getParameter("id");
    if (hotelId == null || hotelId.isEmpty()) {
        response.sendRedirect("hotels-list.jsp");
        return;
    }
    
    DatabaseManager dbManager = DatabaseManager.getInstance();
    Hotel hotel = dbManager.getHotelById(hotelId);
    
    if (hotel == null) {
        response.sendRedirect("hotels-list.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Hotel Details - IslandStay Hotel</title>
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
        .hotel-details-card {
            background: white;
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            padding: 2rem;
            margin-bottom: 2rem;
        }
        .hotel-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 2rem;
            padding-bottom: 1rem;
            border-bottom: 2px solid #ecf0f1;
        }
        .hotel-title {
            font-size: 2rem;
            font-weight: bold;
            color: #2c3e50;
            margin: 0;
        }
        .hotel-id {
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
        .hotel-image-large {
            width: 100%;
            height: 300px;
            object-fit: cover;
            border-radius: 8px;
            margin-bottom: 2rem;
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
        <a href="hotels-list.jsp" class="back-link">← Back to Hotels</a>
        
        <div class="page-header">
            <h2>Hotel Details</h2>
        </div>
        
        <div class="hotel-details-card">
            <% if (hotel.getImagePath() != null && !hotel.getImagePath().isEmpty()) { %>
                <img src="<%= hotel.getImagePath() %>" alt="<%= hotel.getName() %>" class="hotel-image-large">
            <% } else { %>
                <div class="hotel-image-large" style="background-color: #f8f9fa; display: flex; align-items: center; justify-content: center; color: #6c757d;">
                    No Image Available
                </div>
            <% } %>
            <div class="hotel-header">
                <h1 class="hotel-title"><%= hotel.getName() %></h1>
                <span class="hotel-id">ID: <%= hotel.getHotelId() %></span>
            </div>
            
            <div class="detail-grid">
                <div class="detail-item">
                    <div class="detail-label">Hotel Name</div>
                    <div class="detail-value"><%= hotel.getName() %></div>
                </div>
                
                <div class="detail-item">
                    <div class="detail-label">Hotel ID</div>
                    <div class="detail-value"><%= hotel.getHotelId() %></div>
                </div>
                
                <div class="detail-item">
                    <div class="detail-label">Location</div>
                    <div class="detail-value"><%= hotel.getLocation() %></div>
                </div>
                
                <div class="detail-item">
                    <div class="detail-label">Contact</div>
                    <div class="detail-value"><%= hotel.getContact() %></div>
                </div>
                
                <div class="detail-item">
                    <div class="detail-label">Total Rooms</div>
                    <div class="detail-value"><%= hotel.getTotalRooms() %></div>
                </div>
            </div>
            
            <div class="actions">
                <a href="hotel-edit.jsp?id=<%= hotel.getHotelId() %>" class="btn btn-primary">Edit Hotel</a>
                <a href="hotels-list.jsp" class="btn btn-secondary">Back to List</a>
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
