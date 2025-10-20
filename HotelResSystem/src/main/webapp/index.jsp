<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="org.example.model.Admin" %>
<%@ page import="org.example.database.DatabaseManager" %>
<%
    // Simple authentication check
    String email = request.getParameter("email");
    String password = request.getParameter("password");
    String userType = request.getParameter("userType");
    String error = null;
    Admin admin = null;
    
    if (email != null && password != null && userType != null) {
        DatabaseManager dbManager = DatabaseManager.getInstance();
        admin = dbManager.getAdminByEmail(email);
        
        if (admin != null && admin.getPassword().equals(password) && admin.getAdminType().equals(userType)) {
            session.setAttribute("admin", admin);
            if ("MAIN".equals(userType)) {
                response.sendRedirect("main-admin-dashboard.jsp");
                return;
            } else if ("STAFF".equals(userType)) {
                response.sendRedirect("staff-admin-dashboard.jsp");
                return;
            }
        } else {
            error = "Invalid credentials";
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login - IslandStay Hotel</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background-color: #f5f5f5;
            margin: 0;
            padding: 0;
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
        }
        .login-container {
            background: white;
            padding: 2rem;
            border-radius: 8px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.1);
            width: 400px;
            text-align: center;
        }
        .login-header h1 {
            color: #2c3e50;
            margin-bottom: 0.5rem;
        }
        .login-header p {
            color: #7f8c8d;
            margin-bottom: 2rem;
        }
        .form-group {
            margin-bottom: 1.5rem;
            text-align: left;
        }
        .form-group label {
            display: block;
            margin-bottom: 0.5rem;
            font-weight: bold;
            color: #555;
        }
        .form-group input,
        .form-group select {
            width: 100%;
            padding: 0.75rem;
            border: 1px solid #ddd;
            border-radius: 4px;
            font-size: 1rem;
            box-sizing: border-box;
        }
        .btn {
            width: 100%;
            padding: 0.75rem;
            background-color: #3498db;
            color: white;
            border: none;
            border-radius: 4px;
            font-size: 1rem;
            cursor: pointer;
            margin-top: 1rem;
        }
        .btn:hover {
            background-color: #2980b9;
        }
        .error-message {
            background-color: #f8d7da;
            color: #721c24;
            padding: 1rem;
            border-radius: 4px;
            margin-bottom: 1rem;
            border: 1px solid #f5c6cb;
        }
        .demo-credentials {
            margin-top: 2rem;
            padding: 1rem;
            background-color: #f8f9fa;
            border-radius: 4px;
            font-size: 0.9rem;
            text-align: left;
        }
    </style>
</head>
<body>
    <div class="login-container">
        <div class="login-header">
            <h1>IslandStay Hotel</h1>
            <p>Admin Login</p>
        </div>
        
        <% if (error != null) { %>
            <div class="error-message">
                <%= error %>
            </div>
        <% } %>
        
        <form method="post">
            <div class="form-group">
                <label for="email">Email:</label>
                <input type="email" id="email" name="email" value="<%= email != null ? email : "" %>" required>
            </div>
            
            <div class="form-group">
                <label for="password">Password:</label>
                <input type="password" id="password" name="password" required>
            </div>
            
            <div class="form-group">
                <label for="userType">User Type:</label>
                <select id="userType" name="userType" required>
                    <option value="">Select User Type</option>
                    <option value="MAIN" <%= "MAIN".equals(userType) ? "selected" : "" %>>Main Admin</option>
                    <option value="STAFF" <%= "STAFF".equals(userType) ? "selected" : "" %>>Staff Admin</option>
                </select>
            </div>
            
            <button type="submit" class="btn">Login</button>
        </form>
        
        <div class="demo-credentials">
            <strong>Demo Credentials:</strong><br>
            <strong>Main Admin:</strong><br>
            Email: admin@islandstay.com<br>
            Password: admin123<br>
            User Type: Main Admin<br><br>
            <strong>Staff Admin:</strong><br>
            Email: staff@islandstay.com<br>
            Password: staff123<br>
            User Type: Staff Admin
        </div>
        
        <div class="nav-links">
            <a href="tourist-login.jsp">Tourist Login</a>
        </div>
    </div>
</body>
</html>