<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
// Redirect to dashboard if logged in, otherwise to login
if(session.getAttribute("userId") != null) {
    response.sendRedirect("dashboard.jsp");
} else {
    response.sendRedirect("login.jsp");
}
%>
