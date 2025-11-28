<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
// Check if user is logged in
if(session.getAttribute("userId") == null) {
    response.sendRedirect("login.jsp");
    return;
}
%>
<html>
<head>
    <title>Success</title>
    <link rel="stylesheet" href="style.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;600&display=swap" rel="stylesheet">
    <style>
        .success-container {
            width: 100%;
            max-width: 550px;
            margin: 100px auto;
            padding: 50px;
            background: rgba(255,255,255,0.08);
            backdrop-filter: blur(20px) saturate(180%);
            border-radius: 24px;
            box-shadow: 0 8px 32px rgba(0,0,0,0.3);
            border: 1px solid rgba(255,255,255,0.1);
            text-align: center;
            position: relative;
            overflow: hidden;
            animation: slideUp 0.6s ease-out;
        }
        .success-container::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 4px;
            background: linear-gradient(90deg, #2ecc71, #4ecdc4);
        }
        .success-container h2 {
            color: #2ecc71;
            margin-bottom: 30px;
            font-size: 32px;
            font-weight: 700;
        }
        .success-container a {
            display: inline-block;
            margin: 10px;
            padding: 14px 28px;
            background: linear-gradient(135deg, #00eaff, #4ecdc4);
            color: #0a0e27;
            text-decoration: none;
            border-radius: 12px;
            font-weight: 700;
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
            box-shadow: 0 4px 15px rgba(0,234,255,0.4);
        }
        .success-container a:hover {
            transform: translateY(-3px);
            box-shadow: 0 8px 25px rgba(0,234,255,0.6);
        }
        .success-container a i {
            margin-right: 8px;
        }
    </style>
</head>
<body>

<div class="navbar">
    <h2 class="logo"><i class="fas fa-wallet"></i> Expense Tracker</h2>
    <div>
        <a href="addexpense.jsp"><i class="fas fa-plus-circle"></i> Add Expense</a>
        <a href="dashboard.jsp"><i class="fas fa-chart-line"></i> Dashboard</a>
        <a href="goals.jsp"><i class="fas fa-bullseye"></i> Goals</a>
        <a href="chatbot.jsp"><i class="fas fa-robot"></i> AI Advisor</a>
        <a href="logout.jsp" class="logout-btn"><i class="fas fa-sign-out-alt"></i> Logout</a>
    </div>
</div>

<div class="success-container fade-in">
    <div style="font-size: 64px; margin-bottom: 20px;">
        <i class="fas fa-check-circle" style="color: #2ecc71;"></i>
    </div>
    <h2>Expense Added Successfully!</h2>
    <p style="color: rgba(255,255,255,0.7); margin-bottom: 30px;">Your expense has been recorded and saved.</p>

    <a href="addexpense.jsp"><i class="fas fa-plus-circle"></i> Add More Expense</a>
    <a href="dashboard.jsp"><i class="fas fa-chart-line"></i> View Dashboard</a>
</div>

</body>
</html>
