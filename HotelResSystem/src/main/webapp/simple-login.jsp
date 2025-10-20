<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Simple Login Test</title>
</head>
<body>
    <h1>Simple Login Test</h1>
    <p>This is a test page to check if JSP is working.</p>
    
    <form method="post">
        <div>
            <label for="email">Email:</label>
            <input type="email" id="email" name="email" required>
        </div>
        
        <div>
            <label for="password">Password:</label>
            <input type="password" id="password" name="password" required>
        </div>
        
        <button type="submit">Login</button>
    </form>
    
    <p>Email: <%= request.getParameter("email") %></p>
    <p>Password: <%= request.getParameter("password") %></p>
</body>
</html>
