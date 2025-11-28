<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%
// Check if user is logged in
if(session.getAttribute("userId") == null) {
    response.sendRedirect("login.jsp");
    return;
}

Integer userId = (Integer) session.getAttribute("userId");

String goalName = request.getParameter("goal_name");
String targetAmount = request.getParameter("target_amount");
String targetDate = request.getParameter("target_date");
String description = request.getParameter("description");

if(goalName != null && targetAmount != null) {
    String url = "jdbc:mysql://localhost:3306/expense_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
    String dbUser = "root";
    String dbPassword = "admin";

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection(url, dbUser, dbPassword);

        PreparedStatement pstmt = con.prepareStatement(
            "INSERT INTO goals(user_id, goal_name, target_amount, target_date, description) VALUES (?, ?, ?, ?, ?)"
        );

        pstmt.setInt(1, userId);
        pstmt.setString(2, goalName);
        pstmt.setDouble(3, Double.parseDouble(targetAmount));
        if(targetDate != null && !targetDate.isEmpty()) {
            pstmt.setString(4, targetDate);
        } else {
            pstmt.setNull(4, java.sql.Types.DATE);
        }
        if(description != null && !description.isEmpty()) {
            pstmt.setString(5, description);
        } else {
            pstmt.setNull(5, java.sql.Types.VARCHAR);
        }

        int row = pstmt.executeUpdate();
        if (row > 0) {
            response.sendRedirect("goals.jsp?success=" + java.net.URLEncoder.encode("Goal created successfully!", "UTF-8"));
            con.close();
            return;
        }
        con.close();
    } catch (Exception e) {
        response.sendRedirect("goals.jsp?error=" + java.net.URLEncoder.encode(e.getMessage(), "UTF-8"));
        return;
    }
}

response.sendRedirect("goals.jsp");
%>

