<%@ page import="java.sql.*" %>

<html>
<head>
    <title>All Expenses</title>
</head>
<body>

<h2>Expense List</h2>

<table border="1" cellpadding="10">
    <tr>
        <th>ID</th>
        <th>Title</th>
        <th>Amount</th>
        <th>Category</th>
        <th>Date</th>
    </tr>

<%
try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    Connection con = DriverManager.getConnection(
        "jdbc:mysql://localhost:3306/expense_db",
        "root",
        "admin"
    );

    Statement stmt = con.createStatement();
    ResultSet rs = stmt.executeQuery("SELECT * FROM expenses");

    while(rs.next()) {
%>

<tr>
    <td><%= rs.getInt("id") %></td>
    <td><%= rs.getString("title") %></td>
    <td><%= rs.getDouble("amount") %></td>
    <td><%= rs.getString("category") %></td>
    <td><%= rs.getString("date") %></td>
</tr>

<%
    }
} catch(Exception e) {
    out.println(e);
}
%>

</table>

<br><br>
<a href="addexpense.jsp">Add Another Expense</a>

</body>
</html>
