<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="org.example.model.Admin" %>
<%@ page import="org.example.database.DatabaseManager" %>
<%
    Admin admin = (Admin) session.getAttribute("admin");
    if (admin == null || !"STAFF".equals(admin.getAdminType())) {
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
    <title>Staff Admin Dashboard - IslandStay Hotel</title>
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
        .btn-success {
            background-color: #27ae60;
            color: white;
        }
        .btn-success:hover {
            background-color: #229954;
        }
        .welcome {
            background: white;
            padding: 2rem;
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            margin-bottom: 2rem;
        }
        .recent-reservations {
            background: white;
            padding: 1.5rem;
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            margin-bottom: 2rem;
        }
        .reservation-item {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 1rem;
            border-bottom: 1px solid #ecf0f1;
        }
        .reservation-item:last-child {
            border-bottom: none;
        }
        .reservation-info h4 {
            margin: 0 0 0.5rem 0;
            color: #2c3e50;
        }
        .reservation-info p {
            margin: 0;
            color: #7f8c8d;
            font-size: 0.9rem;
        }
        .status-badge {
            padding: 0.25rem 0.75rem;
            border-radius: 4px;
            font-size: 0.8rem;
            font-weight: bold;
            text-transform: uppercase;
        }
        .status-pending {
            background-color: #fff3cd;
            color: #856404;
        }
        .status-approved {
            background-color: #d4edda;
            color: #155724;
        }
        .status-cancelled {
            background-color: #f8d7da;
            color: #721c24;
        }
    </style>
</head>
<body>
    <div class="header">
        <h1>IslandStay Hotel</h1>
        <div class="nav-links">
            <a href="reservations-list.jsp">Reservations</a>
            <a href="rooms-list.jsp">Rooms</a>
            <a href="#" onclick="logout()">Logout</a>
        </div>
    </div>

    <div class="container">
        <div class="welcome">
            <h2>Staff Admin Dashboard</h2>
            <p>Welcome, <%= admin != null ? admin.getName() : "Staff Admin" %>!</p>
            <p>Manage reservations and handle customer bookings.</p>
        </div>
        
        <div class="dashboard-cards">
            <div class="dashboard-card">
                <div class="number"><%= dbManager.getAllReservations().size() %></div>
                <h3>Total Reservations</h3>
                <p>Manage all bookings</p>
                <a href="reservations-list.jsp" class="btn btn-primary">View Reservations</a>
            </div>
            
            <div class="dashboard-card">
                <%
                    int pendingCount = 0;
                    for (org.example.model.Reservation reservation : dbManager.getAllReservations()) {
                        if ("Pending".equals(reservation.getStatus())) {
                            pendingCount++;
                        }
                    }
                %>
                <div class="number"><%= pendingCount %></div>
                <h3>Pending Reservations</h3>
                <p>Awaiting approval</p>
                <a href="reservations-list.jsp?status=Pending" class="btn btn-success">Review Pending</a>
            </div>
            
            <div class="dashboard-card">
                <div class="number"><%= dbManager.getAllRooms().size() %></div>
                <h3>Total Rooms</h3>
                <p>View room availability</p>
                <a href="rooms-list.jsp" class="btn btn-primary">View Rooms</a>
            </div>
            
            <div class="dashboard-card">
                <div class="number"><%= dbManager.getAllTourists().size() %></div>
                <h3>Total Tourists</h3>
                <p>Registered customers</p>
                <a href="tourists-list.jsp" class="btn btn-primary">View Tourists</a>
            </div>
        </div>
        
        <div class="recent-reservations">
            <h3>Recent Reservations</h3>
            <% 
                java.util.List<org.example.model.Reservation> recentReservations = dbManager.getAllReservations();
                if (recentReservations.size() > 5) {
                    recentReservations = recentReservations.subList(0, 5);
                }
            %>
            <% if (recentReservations.isEmpty()) { %>
                <p>No reservations found.</p>
            <% } else { %>
                <% for (org.example.model.Reservation reservation : recentReservations) { %>
                    <div class="reservation-item">
                        <div class="reservation-info">
                            <h4>Reservation <%= reservation.getReservationId() %></h4>
                            <p><%= reservation.getHotelNameLocation() %> - Room <%= dbManager.getRoomNumberById(reservation.getRoomId()) %></p>
                            <p>Guest: <%= dbManager.getTouristNameById(reservation.getTouristId()) %> | 
                               Check-in: <%= reservation.getCheckInDateFormatted() %> | 
                               Amount: $<%= String.format("%.2f", reservation.getTotalPrice()) %></p>
                        </div>
                        <div>
                            <span class="status-badge status-<%= reservation.getStatus().toLowerCase() %>">
                                <%= reservation.getStatus() %>
                            </span>
                        </div>
                    </div>
                <% } %>
            <% } %>
        </div>
        
        <div class="welcome">
            <h3>Quick Actions</h3>
            <p> View and manage all reservations</p>
            <p> Approve or cancel pending bookings</p>
            <p> Handle customer inquiries</p>
            <p> Monitor payment status</p>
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
