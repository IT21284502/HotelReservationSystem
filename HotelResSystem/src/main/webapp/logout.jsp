<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // Clear all session attributes
    session.invalidate();
    
    // Redirect to appropriate login page
    response.sendRedirect("index.jsp");
%>