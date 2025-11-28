<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%
// Check if user is logged in
if(session.getAttribute("userId") == null) {
    response.sendRedirect("login.jsp");
    return;
}

Integer userId = (Integer) session.getAttribute("userId");
String username = (String) session.getAttribute("username");

String title = request.getParameter("title");
String amount = request.getParameter("amount");
String category = request.getParameter("category");
String date = request.getParameter("date");

if(title != null && amount != null && category != null && date != null) {
    String url = "jdbc:mysql://localhost:3306/expense_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
    String dbUser = "root";
    String dbPassword = "admin";

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection(url, dbUser, dbPassword);

        PreparedStatement pstmt = con.prepareStatement("INSERT INTO expenses(title, amount, category, date, user_id) VALUES (?, ?, ?, ?, ?)");

        pstmt.setString(1, title);
        pstmt.setDouble(2, Double.parseDouble(amount));
        pstmt.setString(3, category);
        pstmt.setString(4, date);
        pstmt.setInt(5, userId);

        int row = pstmt.executeUpdate();
        if (row > 0) {
            response.sendRedirect("success.jsp");
            return;
        }
        con.close();
    } catch (Exception e) {
        out.println("Error: " + e.getMessage());
    }
}
%>
<html>
<head>
    <title>Expense Tracker | Add Expense</title>
    <link rel="stylesheet" href="style.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;600&display=swap" rel="stylesheet">
</head>
<body>

<!-- NAVBAR -->
<div class="navbar">
    <h2 class="logo"><i class="fas fa-wallet"></i> Expense Tracker</h2>
    <div>
        <span style="margin-right: 20px; color: #00eaff;"><i class="fas fa-user"></i> <%= username %></span>
        <a href="addexpense.jsp"><i class="fas fa-plus-circle"></i> Add Expense</a>
        <a href="dashboard.jsp"><i class="fas fa-chart-line"></i> Dashboard</a>
        <a href="goals.jsp"><i class="fas fa-bullseye"></i> Goals</a>
        <a href="chatbot.jsp"><i class="fas fa-robot"></i> AI Advisor</a>
        <a href="logout.jsp" class="logout-btn"><i class="fas fa-sign-out-alt"></i> Logout</a>
    </div>
</div>

<!-- MAIN CARD FORM -->
<div class="glass-card fade-in">
    <h2><i class="fas fa-plus-circle"></i> Add Expense</h2>

    <form action="addexpense.jsp" method="post">

        <div class="input-group">
            <input type="text" name="title" required>
            <label>Expense Title</label>
        </div>

        <div class="input-group">
            <input type="number" name="amount" step="0.01" required>
            <label>Amount</label>
        </div>

        <div class="input-group">
            <input type="text" name="category" required>
            <label>Category</label>
        </div>

        <div class="input-group">
            <input type="date" name="date" required>
            <label>Date</label>
        </div>

        <button class="btn-primary" type="submit"><i class="fas fa-save"></i> Add Expense</button>
    </form>
</div>

</body>
</html>
