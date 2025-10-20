<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="org.example.database.DatabaseManager" %>
<%@ page import="org.example.model.Tourist" %>
<%@ page import="org.example.model.Hotel" %>
<%@ page import="org.example.model.Room" %>
<%@ page import="java.util.List" %>
<%@ page import="java.time.LocalDate" %>
<%
    Tourist tourist = (Tourist) session.getAttribute("tourist");
    if (tourist == null) {
        response.sendRedirect("tourist-login.jsp");
        return;
    }
    
    String hotelId = request.getParameter("hotelId");
    if (hotelId == null) {
        response.sendRedirect("tourist-dashboard.jsp");
        return;
    }
    
    DatabaseManager dbManager = DatabaseManager.getInstance();
    Hotel hotel = dbManager.getHotelById(hotelId);
    if (hotel == null) {
        response.sendRedirect("tourist-dashboard.jsp");
        return;
    }
    
    List<Room> rooms = dbManager.getRoomsByHotelId(hotelId);
    
    // Get today's date for availability checking
    LocalDate today = LocalDate.now();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= hotelName %> - Rooms</title>
    <link rel="stylesheet" href="css/style.css">
    <style>
        .hotel-header {
            background: linear-gradient(135deg, #2c3e50 0%, #34495e 100%);
            color: white;
            padding: 2rem;
            margin-bottom: 2rem;
            border-radius: 8px;
        }
        .hotel-info {
            display: grid;
            grid-template-columns: 200px 1fr;
            gap: 2rem;
            align-items: center;
        }
        .hotel-image {
            width: 200px;
            height: 150px;
            object-fit: cover;
            border-radius: 8px;
        }
        .hotel-details h1 {
            margin: 0 0 0.5rem 0;
            font-size: 2rem;
        }
        .hotel-details p {
            margin: 0.25rem 0;
            opacity: 0.9;
        }
        .rooms-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 1.5rem;
            margin-top: 2rem;
        }
        .room-card {
            background: white;
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            overflow: hidden;
            transition: transform 0.2s ease;
        }
        .room-card:hover {
            transform: translateY(-2px);
        }
        .room-image {
            width: 100%;
            height: 200px;
            object-fit: cover;
        }
        .room-info {
            padding: 1.5rem;
        }
        .room-title {
            font-size: 1.2rem;
            font-weight: bold;
            margin-bottom: 0.5rem;
            color: #2c3e50;
        }
        .room-type {
            color: #7f8c8d;
            margin-bottom: 0.5rem;
        }
        .room-price {
            font-size: 1.1rem;
            font-weight: bold;
            color: #27ae60;
            margin-bottom: 1rem;
        }
        .room-facilities {
            color: #555;
            font-size: 0.9rem;
            margin-bottom: 1rem;
        }
        .room-actions {
            display: flex;
            gap: 0.5rem;
        }
        .btn-small {
            padding: 0.5rem 1rem;
            font-size: 0.9rem;
        }
        .availability-badge {
            display: inline-block;
            padding: 0.25rem 0.5rem;
            border-radius: 4px;
            font-size: 0.8rem;
            font-weight: bold;
            text-transform: uppercase;
            margin-bottom: 0.5rem;
        }
        .available {
            background-color: #d4edda;
            color: #155724;
        }
        .booked {
            background-color: #f8d7da;
            color: #721c24;
        }
        @media (max-width: 768px) {
            .hotel-info {
                grid-template-columns: 1fr;
                text-align: center;
            }
            .rooms-grid {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>
<body>
    <div class="header">
        <h1>IslandStay Hotel</h1>
        <div class="nav-links">
            <a href="logout.jsp">Logout</a>
            <a href="tourist-profile.jsp">Profile</a>
        </div>
    </div>

    <div class="container">
        <div class="hotel-header">
            <div class="hotel-info">
                <img src="<%= hotel.getImagePath() != null ? hotel.getImagePath() : "images/hotel-photos/default.jpg" %>" alt="Hotel Image" class="hotel-image">
                <div class="hotel-details">
                    <h1><%= hotel.getName() %></h1>
                    <p><strong>Location:</strong> <%= hotel.getLocation() %></p>
                    <p><strong>Contact:</strong> <%= hotel.getContact() %></p>
                    <p><strong>Total Rooms:</strong> <%= rooms.size() %></p>
                </div>
            </div>
        </div>

        <div class="card">
            <h2>Available Rooms</h2>
            <div class="rooms-grid">
                <% for (Room room : rooms) { %>
                    <div class="room-card">
                        <img src="<%= room.getImagePath() != null ? room.getImagePath() : "images/room-photos/default.jpg" %>" alt="Room Image" class="room-image">
                        <div class="room-info">
                            <div class="room-title"><%= room.getRoomNumber() %></div>
                            <div class="room-type"><%= room.getType() %></div>
                            <div class="availability-badge <%= "Available".equals(room.getAvailability()) ? "available" : "booked" %>">
                                <%= room.getAvailability() %>
                            </div>
                            <div class="room-price">$<%= String.format("%.0f", room.getPrice()) %> per night</div>
                            <div class="room-facilities">Facilities: <%= room.getFacilities() != null ? room.getFacilities() : "Standard amenities" %></div>
                            <div class="room-actions">
                                <a href="room-details.jsp?roomId=<%= room.getRoomId() %>" class="btn btn-primary btn-small">View Details</a>
                            </div>
                        </div>
                    </div>
                <% } %>
            </div>
        </div>

        <div style="text-align: center; margin-top: 2rem;">
            <a href="tourist-dashboard.jsp" class="btn btn-secondary">Back to Hotels</a>
        </div>
    </div>
</body>
</html>
