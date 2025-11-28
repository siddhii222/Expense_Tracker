<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%
String username = request.getParameter("username");
String email = request.getParameter("email");
String password = request.getParameter("password");

String errorMsg = "";
String successMsg = "";

if(username != null && email != null && password != null) {
    String url = "jdbc:mysql://localhost:3306/expense_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
    String dbUser = "root";
    String dbPassword = "admin";

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection(url, dbUser, dbPassword);
        
        // Check if username or email already exists
        PreparedStatement checkStmt = con.prepareStatement("SELECT * FROM users WHERE username = ? OR email = ?");
        checkStmt.setString(1, username);
        checkStmt.setString(2, email);
        ResultSet rs = checkStmt.executeQuery();
        
        if(rs.next()) {
            errorMsg = "Username or Email already exists!";
        } else {
            // Insert new user
            PreparedStatement pstmt = con.prepareStatement("INSERT INTO users(username, email, password) VALUES (?, ?, ?)");
            pstmt.setString(1, username);
            pstmt.setString(2, email);
            pstmt.setString(3, password);
            
            int row = pstmt.executeUpdate();
            if (row > 0) {
                successMsg = "Registration successful! Please login.";
            }
        }
        con.close();
    } catch(Exception e) {
        errorMsg = "Error: " + e.getMessage();
    }
}
%>
<html>
<head>
    <title>Register | Expense Tracker</title>
    <link rel="stylesheet" href="style.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;600&display=swap" rel="stylesheet">
</head>
<body>

<div class="navbar">
    <h2 class="logo"><i class="fas fa-wallet"></i> Expense Tracker</h2>
    <a href="login.jsp"><i class="fas fa-sign-in-alt"></i> Login</a>
</div>

<div class="glass-card fade-in">
    <h2><i class="fas fa-user-plus"></i> Create Account</h2>
    
    <% if(!errorMsg.equals("")) { %>
        <div style="color: #ff4757; margin-bottom: 15px; padding: 10px; background: rgba(255,71,87,0.2); border-radius: 8px;">
            <%= errorMsg %>
        </div>
    <% } %>
    
    <% if(!successMsg.equals("")) { %>
        <div style="color: #2ecc71; margin-bottom: 15px; padding: 10px; background: rgba(46,204,113,0.2); border-radius: 8px;">
            <%= successMsg %>
        </div>
    <% } %>

    <form method="post" action="register.jsp">
        <div class="input-group">
            <input type="text" name="username" required>
            <label>Username</label>
        </div>

        <div class="input-group">
            <input type="email" name="email" required>
            <label>Email</label>
        </div>

        <div class="input-group">
            <input type="password" name="password" required>
            <label>Password</label>
        </div>

        <button class="btn-primary" type="submit"><i class="fas fa-user-plus"></i> Register</button>
    </form>
    
    <p style="margin-top: 20px; color: #dcdcdc;">
        Already have an account? <a href="login.jsp" style="color: #00eaff; text-decoration: none;">Login here</a>
    </p>
</div>

</body>
</html>

