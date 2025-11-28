<%@ page contentType="application/json;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="com.google.gson.*" %>
<%
// Check if user is logged in
if(session.getAttribute("userId") == null) {
    response.sendError(HttpServletResponse.SC_UNAUTHORIZED, "Not logged in");
    return;
}

Integer userId = (Integer) session.getAttribute("userId");
String chartType = request.getParameter("type"); // category, trend, top

String url = "jdbc:mysql://localhost:3306/expense_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
String dbUser = "root";
String dbPassword = "admin";

Gson gson = new Gson();
JsonObject result = new JsonObject();

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    Connection con = DriverManager.getConnection(url, dbUser, dbPassword);
    
    if("category".equals(chartType)) {
        // Pie chart data - category-wise spending
        PreparedStatement pstmt = con.prepareStatement(
            "SELECT category, SUM(amount) as total FROM expenses WHERE user_id = ? GROUP BY category ORDER BY total DESC"
        );
        pstmt.setInt(1, userId);
        ResultSet rs = pstmt.executeQuery();
        
        JsonArray labels = new JsonArray();
        JsonArray data = new JsonArray();
        JsonArray colors = new JsonArray();
        
        // Premium color palette
        String[] colorPalette = {
            "#00eaff", "#ff6b6b", "#4ecdc4", "#ffe66d", "#a8e6cf",
            "#ffd93d", "#6bcf7f", "#4d96ff", "#9b59b6", "#e74c3c",
            "#f39c12", "#1abc9c", "#3498db", "#e67e22", "#95a5a6"
        };
        
        int colorIndex = 0;
        while(rs.next()) {
            labels.add(rs.getString("category"));
            data.add(rs.getDouble("total"));
            colors.add(colorPalette[colorIndex % colorPalette.length]);
            colorIndex++;
        }
        
        result.add("labels", labels);
        result.add("data", data);
        result.add("colors", colors);
        
    } else if("trend".equals(chartType)) {
        // Line chart data - daily trend (last 30 days)
        PreparedStatement pstmt = con.prepareStatement(
            "SELECT DATE(date) as expense_date, SUM(amount) as daily_total " +
            "FROM expenses WHERE user_id = ? AND date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY) " +
            "GROUP BY DATE(date) ORDER BY expense_date ASC"
        );
        pstmt.setInt(1, userId);
        ResultSet rs = pstmt.executeQuery();
        
        JsonArray labels = new JsonArray();
        JsonArray data = new JsonArray();
        
        while(rs.next()) {
            labels.add(rs.getString("expense_date"));
            data.add(rs.getDouble("daily_total"));
        }
        
        result.add("labels", labels);
        result.add("data", data);
        
    } else if("top".equals(chartType)) {
        // Bar chart data - top 10 spending categories
        PreparedStatement pstmt = con.prepareStatement(
            "SELECT category, SUM(amount) as total FROM expenses WHERE user_id = ? " +
            "GROUP BY category ORDER BY total DESC LIMIT 10"
        );
        pstmt.setInt(1, userId);
        ResultSet rs = pstmt.executeQuery();
        
        JsonArray labels = new JsonArray();
        JsonArray data = new JsonArray();
        
        while(rs.next()) {
            labels.add(rs.getString("category"));
            data.add(rs.getDouble("total"));
        }
        
        result.add("labels", labels);
        result.add("data", data);
    }
    
    con.close();
    out.print(gson.toJson(result));
    
} catch(Exception e) {
    JsonObject error = new JsonObject();
    error.addProperty("error", e.getMessage());
    out.print(gson.toJson(error));
    System.err.println("Error fetching chart data: " + e.getMessage());
    e.printStackTrace();
}
%>

