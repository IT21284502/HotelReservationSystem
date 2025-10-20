<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="org.example.model.Admin" %>
<%@ page import="org.example.database.DatabaseManager" %>
<%
    Admin admin = (Admin) session.getAttribute("admin");
    if (admin == null || !"MAIN".equals(admin.getAdminType())) {
        response.sendRedirect("index.jsp");
        return;
    }
    DatabaseManager dbManager = DatabaseManager.getInstance();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Main Admin Dashboard - IslandStay Hotel</title>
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
        .dashboard-cards {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }
        .dashboard-card {
            background: white;
            padding: 1.5rem;
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            text-align: center;
        }
        .dashboard-card h3 {
            color: #2c3e50;
            margin-bottom: 0.5rem;
        }
        .dashboard-card .number {
            font-size: 2rem;
            font-weight: bold;
            color: #3498db;
            margin-bottom: 0.5rem;
        }
        .btn {
            padding: 0.75rem 1.5rem;
            border: none;
            border-radius: 4px;
            font-size: 1rem;
            cursor: pointer;
            text-decoration: none;
            display: inline-block;
            margin-top: 1rem;
        }
        .btn-primary {
            background-color: #3498db;
            color: white;
        }
        .btn-primary:hover {
            background-color: #2980b9;
        }
        .welcome {
            background: white;
            padding: 2rem;
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            margin-bottom: 2rem;
        }
    </style>
</head>
<body>
    <div class="header">
        <h1>IslandStay Hotel</h1>
        <div class="nav-links">
            <a href="hotels-list.jsp">Hotels</a>
            <a href="rooms-list.jsp">Rooms</a>
            <a href="#" onclick="logout()">Logout</a>
        </div>
    </div>

    <div class="container">
        <div class="welcome">
            <h2>Main Admin Dashboard</h2>
            <p>Welcome, <%= admin != null ? admin.getName() : "Admin" %>!</p>
        </div>
        
        <div class="dashboard-cards">
            <div class="dashboard-card">
                <div class="number"><%= dbManager.getAllHotels().size() %></div>
                <h3>Total Hotels</h3>
                <p>Manage hotel information</p>
                <a href="hotels-list.jsp" class="btn btn-primary">Manage Hotels</a>
            </div>
            
            <div class="dashboard-card">
                <div class="number"><%= dbManager.getAllRooms().size() %></div>
                <h3>Total Rooms</h3>
                <p>Manage room information</p>
                <a href="rooms-list.jsp" class="btn btn-primary">Manage Rooms</a>
            </div>
        </div>
        
        <div style="background: white; padding: 1.5rem; border-radius: 8px; margin-top: 2rem; box-shadow: 0 2px 4px rgba(0,0,0,0.1);">
            <h3 style="margin-top: 0; color: #2c3e50;">Room Price Statistics</h3>
            
            <div style="display: grid; grid-template-columns: repeat(3, 1fr); gap: 1.5rem; margin-top: 1rem;">
                <div style="background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); padding: 1.5rem; border-radius: 8px; color: white;">
                    <div style="font-size: 0.9rem; opacity: 0.9; margin-bottom: 0.5rem;">Average Room Price</div>
                    <div style="font-size: 2rem; font-weight: bold;">$<%= String.format("%.2f", dbManager.getSystemAvgPrice()) %></div>
                    <div style="font-size: 0.8rem; opacity: 0.8; margin-top: 0.5rem;">Across all hotels</div>
                </div>
                
                <% 
                String cheapestHotel = dbManager.getCheapestRoomHotel();
                double cheapestPrice = dbManager.getCheapestRoomPrice();
                %>
                <div style="background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%); padding: 1.5rem; border-radius: 8px; color: white;">
                    <div style="font-size: 0.9rem; opacity: 0.9; margin-bottom: 0.5rem;">Cheapest Room</div>
                    <div style="font-size: 2rem; font-weight: bold;">$<%= String.format("%.2f", cheapestPrice) %></div>
                    <div style="font-size: 0.85rem; opacity: 0.9; margin-top: 0.5rem;">
                        <%= cheapestHotel != null ? cheapestHotel : "N/A" %>
                    </div>
                </div>
                
                <% 
                String expensiveHotel = dbManager.getExpensiveRoomHotel();
                double expensivePrice = dbManager.getExpensiveRoomPrice();
                %>
                <div style="background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%); padding: 1.5rem; border-radius: 8px; color: white;">
                    <div style="font-size: 0.9rem; opacity: 0.9; margin-bottom: 0.5rem;">Most Expensive Room</div>
                    <div style="font-size: 2rem; font-weight: bold;">$<%= String.format("%.2f", expensivePrice) %></div>
                    <div style="font-size: 0.85rem; opacity: 0.9; margin-top: 0.5rem;">
                        <%= expensiveHotel != null ? expensiveHotel : "N/A" %>
                    </div>
                </div>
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
