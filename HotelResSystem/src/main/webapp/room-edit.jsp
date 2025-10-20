<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="org.example.model.Admin" %>
<%@ page import="org.example.model.Room" %>
<%@ page import="org.example.model.Hotel" %>
<%@ page import="org.example.database.DatabaseManager" %>
<%@ page import="java.util.List" %>
<%
    Admin admin = (Admin) session.getAttribute("admin");
    if (admin == null || !"MAIN".equals(admin.getAdminType())) {
        response.sendRedirect("index.jsp");
        return;
    }
    
    String roomId = request.getParameter("id");
    Room room = null;
    boolean isEdit = false;
    
    DatabaseManager dbManager = DatabaseManager.getInstance();
    List<Hotel> hotels = dbManager.getAllHotels();
    
    if (roomId != null && !roomId.isEmpty()) {
        room = dbManager.getRoomById(roomId);
        isEdit = true;
    }
    
    // Handle form submission
    if ("POST".equals(request.getMethod())) {
        String roomNumber = request.getParameter("roomNumber");
        String hotelId = request.getParameter("hotelId");
        String type = request.getParameter("type");
        String priceStr = request.getParameter("price");
        String availability = request.getParameter("availability");
        String facilities = request.getParameter("facilities");
        String imagePath = request.getParameter("imagePath");
        
        if (roomNumber != null && hotelId != null && type != null && priceStr != null && availability != null && facilities != null) {
            try {
                double price = Double.parseDouble(priceStr);
                
                if (isEdit && room != null) {
                    room.setRoomNumber(roomNumber);
                    room.setHotelId(hotelId);
                    room.setType(type);
                    room.setPrice(price);
                    room.setAvailability(availability);
                    room.setFacilities(facilities);
                    if (imagePath != null && !imagePath.isEmpty()) {
                        room.setImagePath(imagePath);
                    }
                    dbManager.updateRoom(room);
                } else {
                    Room newRoom = new Room(null, roomNumber, hotelId, type, price, availability, facilities, imagePath);
                    dbManager.addRoom(newRoom);
                }
                
                response.sendRedirect("rooms-list.jsp");
                return;
            } catch (NumberFormatException e) {
                // Handle invalid number
            }
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= isEdit ? "Edit Room" : "Add Room" %> - IslandStay Hotel</title>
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
        .page-header {
            margin-bottom: 2rem;
        }
        .page-header h2 {
            color: #2c3e50;
            margin: 0;
        }
        .form-card {
            background: white;
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            padding: 2rem;
        }
        .form-group {
            margin-bottom: 1.5rem;
        }
        .form-group label {
            display: block;
            margin-bottom: 0.5rem;
            font-weight: bold;
            color: #2c3e50;
        }
        .form-group input,
        .form-group select,
        .form-group textarea {
            width: 100%;
            padding: 0.75rem;
            border: 1px solid #ddd;
            border-radius: 4px;
            font-size: 1rem;
            box-sizing: border-box;
        }
        .form-group input:focus,
        .form-group select:focus,
        .form-group textarea:focus {
            outline: none;
            border-color: #3498db;
            box-shadow: 0 0 0 2px rgba(52, 152, 219, 0.2);
        }
        .form-group textarea {
            resize: vertical;
            min-height: 80px;
        }
        .btn {
            padding: 0.75rem 1.5rem;
            border: none;
            border-radius: 4px;
            font-size: 1rem;
            cursor: pointer;
            text-decoration: none;
            display: inline-block;
            margin-right: 1rem;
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
        .form-actions {
            display: flex;
            gap: 1rem;
            margin-top: 2rem;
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
            <h2><%= isEdit ? "Edit Room" : "Add New Room" %></h2>
        </div>
        
        <div class="form-card">
            <form method="post">
                <div class="form-group">
                    <label for="roomNumber">Room Number:</label>
                    <input type="text" id="roomNumber" name="roomNumber" 
                           value="<%= room != null ? room.getRoomNumber() : "" %>" required>
                </div>
                
                <div class="form-group">
                    <label for="hotelId">Hotel:</label>
                    <select id="hotelId" name="hotelId" required>
                        <option value="">Select Hotel</option>
                        <% for (Hotel hotel : hotels) { %>
                            <option value="<%= hotel.getHotelId() %>" 
                                    <%= (room != null && hotel.getHotelId().equals(room.getHotelId())) ? "selected" : "" %>>
                                <%= hotel.getName() %>
                            </option>
                        <% } %>
                    </select>
                </div>
                
                <div class="form-group">
                    <label for="type">Room Type:</label>
                    <select id="type" name="type" required>
                        <option value="">Select Room Type</option>
                        <option value="Standard" <%= (room != null && "Standard".equals(room.getType())) ? "selected" : "" %>>Standard Room</option>
                        <option value="Deluxe" <%= (room != null && "Deluxe".equals(room.getType())) ? "selected" : "" %>>Deluxe Room</option>
                        <option value="Executive" <%= (room != null && "Executive".equals(room.getType())) ? "selected" : "" %>>Executive Room</option>
                        <option value="Suite" <%= (room != null && "Suite".equals(room.getType())) ? "selected" : "" %>>Suite</option>
                        <option value="Presidential Suite" <%= (room != null && "Presidential Suite".equals(room.getType())) ? "selected" : "" %>>Presidential Suite</option>
                        <option value="Family Room" <%= (room != null && "Family Room".equals(room.getType())) ? "selected" : "" %>>Family Room</option>
                        <option value="Junior Suite" <%= (room != null && "Junior Suite".equals(room.getType())) ? "selected" : "" %>>Junior Suite</option>
                        <option value="Ocean View" <%= (room != null && "Ocean View".equals(room.getType())) ? "selected" : "" %>>Ocean View Room</option>
                        <option value="Garden View" <%= (room != null && "Garden View".equals(room.getType())) ? "selected" : "" %>>Garden View Room</option>
                        <option value="Penthouse" <%= (room != null && "Penthouse".equals(room.getType())) ? "selected" : "" %>>Penthouse</option>
                    </select>
                </div>
                
                <div class="form-group">
                    <label for="price">Price ($):</label>
                    <input type="number" id="price" name="price" step="0.01" min="0"
                           value="<%= room != null ? room.getPrice() : "" %>" required>
                </div>
                
                <div class="form-group">
                    <label for="availability">Availability:</label>
                    <select id="availability" name="availability" required>
                        <option value="">Select Availability</option>
                        <option value="Available" <%= (room != null && "Available".equals(room.getAvailability())) ? "selected" : "" %>>Available</option>
                        <option value="Booked" <%= (room != null && "Booked".equals(room.getAvailability())) ? "selected" : "" %>>Booked</option>
                    </select>
                </div>
                
                <div class="form-group">
                    <label for="facilities">Facilities:</label>
                    <textarea id="facilities" name="facilities" required><%= room != null ? room.getFacilities() : "" %></textarea>
                </div>
                
                <div class="form-group">
                    <label for="imagePath">Image Path:</label>
                    <input type="text" id="imagePath" name="imagePath" value="<%= room != null && room.getImagePath() != null ? room.getImagePath() : "" %>" placeholder="e.g., images/room-photos/room1.jpg">
                    <small style="color: #6c757d; display: block; margin-top: 0.25rem;">Enter the relative path to the room image</small>
                </div>
                
                <div class="form-actions">
                    <button type="submit" class="btn btn-primary">
                        <%= isEdit ? "Update Room" : "Add Room" %>
                    </button>
                    <a href="rooms-list.jsp" class="btn btn-secondary">Cancel</a>
                </div>
            </form>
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
