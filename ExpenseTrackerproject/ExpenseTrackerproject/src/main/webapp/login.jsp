<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%
// Check if already logged in - do this FIRST before any processing
if(session.getAttribute("userId") != null) {
    response.sendRedirect("dashboard.jsp");
    return;
}

String username = request.getParameter("username");
String password = request.getParameter("password");

String errorMsg = "";

if(username != null && password != null) {
    String url = "jdbc:mysql://localhost:3306/expense_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
    String dbUser = "root";
    String dbPassword = "admin";

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection(url, dbUser, dbPassword);
        
        PreparedStatement pstmt = con.prepareStatement("SELECT * FROM users WHERE username = ? AND password = ?");
        pstmt.setString(1, username);
        pstmt.setString(2, password);
        
        ResultSet rs = pstmt.executeQuery();
        
        if(rs.next()) {
            // Set session attributes
            session.setAttribute("userId", rs.getInt("id"));
            session.setAttribute("username", rs.getString("username"));
            session.setAttribute("email", rs.getString("email"));
            
            // Redirect to dashboard and stop execution
            response.sendRedirect("dashboard.jsp");
            return;
        } else {
            errorMsg = "Invalid username or password!";
        }
        con.close();
    } catch(Exception e) {
        errorMsg = "Error: " + e.getMessage();
    }
}
%>
<html>
<head>
    <title>Login | Expense Tracker</title>
    <link rel="stylesheet" href="style.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;600&display=swap" rel="stylesheet">
</head>
<body>

<div class="navbar">
    <h2 class="logo"><i class="fas fa-wallet"></i> Expense Tracker</h2>
    <a href="register.jsp"><i class="fas fa-user-plus"></i> Register</a>
</div>

<div class="glass-card fade-in">
    <h2><i class="fas fa-sign-in-alt"></i> Login</h2>
    
    <% if(!errorMsg.equals("")) { %>
        <div style="color: #ff4757; margin-bottom: 15px; padding: 10px; background: rgba(255,71,87,0.2); border-radius: 8px;">
            <%= errorMsg %>
        </div>
    <% } %>

    <form method="post" action="login.jsp">
        <div class="input-group">
            <input type="text" name="username" required>
            <label>Username</label>
        </div>

        <div class="input-group">
            <input type="password" name="password" required>
            <label>Password</label>
        </div>

        <button class="btn-primary" type="submit"><i class="fas fa-sign-in-alt"></i> Login</button>
    </form>
    
    <p style="margin-top: 20px; color: #dcdcdc;">
        Don't have an account? <a href="register.jsp" style="color: #00eaff; text-decoration: none;">Register here</a>
    </p>
</div>

</body>
</html>

