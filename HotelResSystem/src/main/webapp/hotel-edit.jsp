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
    Hotel hotel = null;
    boolean isEdit = false;
    
    if (hotelId != null && !hotelId.isEmpty()) {
        DatabaseManager dbManager = DatabaseManager.getInstance();
        hotel = dbManager.getHotelById(hotelId);
        isEdit = true;
    }
    
    // Handle form submission
    String errorMessage = null;
    if ("POST".equals(request.getMethod())) {
        String name = request.getParameter("name");
        String location = request.getParameter("location");
        String contact = request.getParameter("contact");
        String totalRoomsStr = request.getParameter("totalRooms");
        String imagePath = request.getParameter("imagePath");
        
        if (name != null && location != null && contact != null && totalRoomsStr != null) {
            try {
                int totalRooms = Integer.parseInt(totalRoomsStr);
                DatabaseManager dbManager = DatabaseManager.getInstance();
                
                if (isEdit && hotel != null) {
                    hotel.setName(name);
                    hotel.setLocation(location);
                    hotel.setContact(contact);
                    hotel.setTotalRooms(totalRooms);
                    if (imagePath != null && !imagePath.isEmpty()) {
                        hotel.setImagePath(imagePath);
                    }
                    Hotel result = dbManager.updateHotel(hotel);
                    if (result != null) {
                        response.sendRedirect("hotels-list.jsp");
                        return;
                    } else {
                        errorMessage = "Failed to update hotel. Contact number may already be in use by another hotel.";
                    }
                } else {
                    Hotel newHotel = new Hotel(null, name, location, contact, totalRooms, imagePath);
                    Hotel result = dbManager.addHotel(newHotel);
                    if (result != null) {
                        response.sendRedirect("hotels-list.jsp");
                        return;
                    } else {
                        errorMessage = "Failed to add hotel. Contact number may already be in use by another hotel.";
                    }
                }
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
    <title><%= isEdit ? "Edit Hotel" : "Add Hotel" %> - IslandStay Hotel</title>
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
        .form-group input {
            width: 100%;
            padding: 0.75rem;
            border: 1px solid #ddd;
            border-radius: 4px;
            font-size: 1rem;
            box-sizing: border-box;
        }
        .form-group input:focus {
            outline: none;
            border-color: #3498db;
            box-shadow: 0 0 0 2px rgba(52, 152, 219, 0.2);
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
        .error-message {
            background-color: #f8d7da;
            color: #721c24;
            padding: 1rem;
            border-radius: 8px;
            border: 1px solid #f5c6cb;
            margin-bottom: 1.5rem;
            display: flex;
            align-items: center;
            gap: 0.5rem;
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
            <h2><%= isEdit ? "Edit Hotel" : "Add New Hotel" %></h2>
        </div>
        
        <% if (errorMessage != null) { %>
            <div class="error-message">
                <strong>Error:</strong> <%= errorMessage %>
            </div>
        <% } %>
        
        <div class="form-card">
            <form method="post">
                <div class="form-group">
                    <label for="name">Hotel Name:</label>
                    <input type="text" id="name" name="name" 
                           value="<%= hotel != null ? hotel.getName() : "" %>" required>
                </div>
                
                <div class="form-group">
                    <label for="location">Location:</label>
                    <input type="text" id="location" name="location" 
                           value="<%= hotel != null ? hotel.getLocation() : "" %>" required>
                </div>
                
                <div class="form-group">
                    <label for="contact">Contact:</label>
                    <input type="text" id="contact" name="contact" 
                           value="<%= hotel != null ? hotel.getContact() : "" %>" required>
                </div>
                
                <div class="form-group">
                    <label for="totalRooms">Total Rooms:</label>
                    <input type="number" id="totalRooms" name="totalRooms" 
                           value="<%= hotel != null ? hotel.getTotalRooms() : "" %>" required min="1">
                </div>
                
                <div class="form-group">
                    <label for="imagePath">Image Path:</label>
                    <input type="text" id="imagePath" name="imagePath" value="<%= hotel != null && hotel.getImagePath() != null ? hotel.getImagePath() : "" %>" placeholder="e.g., images/hotel-photos/hotel1.jpg">
                    <small style="color: #6c757d; display: block; margin-top: 0.25rem;">Enter the relative path to the hotel image</small>
                </div>
                
                <div class="form-actions">
                    <button type="submit" class="btn btn-primary">
                        <%= isEdit ? "Update Hotel" : "Add Hotel" %>
                    </button>
                    <a href="hotels-list.jsp" class="btn btn-secondary">Cancel</a>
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
