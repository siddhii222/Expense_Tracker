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

String url = "jdbc:mysql://localhost:3306/expense_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
String dbUser = "root";
String dbPassword = "admin";

double totalExpenses = 0.0;
int expenseCount = 0;
%>
<html>
<head>
    <title>Dashboard | Expense Tracker</title>
    <link rel="stylesheet" href="style.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;600;700&display=swap" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
    <style>
        .stats-container {
            display: flex;
            justify-content: space-around;
            margin: 30px auto;
            max-width: 1400px;
            gap: 20px;
            flex-wrap: wrap;
        }
        .stat-card {
            background: rgba(255,255,255,0.15);
            backdrop-filter: blur(15px);
            border-radius: 15px;
            padding: 25px;
            text-align: center;
            flex: 1;
            min-width: 200px;
            box-shadow: 0 8px 20px rgba(0,0,0,0.3);
            transition: transform 0.3s ease;
        }
        .stat-card:hover {
            transform: translateY(-5px);
        }
        .stat-card h3 {
            margin: 0 0 10px 0;
            font-size: 18px;
            color: #dcdcdc;
        }
        .stat-card .amount {
            font-size: 32px;
            font-weight: 700;
            color: #00eaff;
            margin: 0;
        }
        .dashboard-container {
            max-width: 1400px;
            margin: 0 auto;
            padding: 20px;
        }
        .logout-btn {
            background: #ff4757;
            color: white;
            padding: 8px 20px;
            border-radius: 8px;
            text-decoration: none;
            font-weight: 600;
            transition: 0.3s;
        }
        .logout-btn:hover {
            background: #e84118;
            box-shadow: 0px 0px 10px #ff4757;
        }
        .charts-container {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(400px, 1fr));
            gap: 25px;
            margin: 40px 0;
        }
        .chart-card {
            background: rgba(255,255,255,0.12);
            backdrop-filter: blur(15px);
            border-radius: 20px;
            padding: 25px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.4);
            transition: transform 0.3s ease, box-shadow 0.3s ease;
        }
        .chart-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 15px 40px rgba(0,0,0,0.5);
        }
        .chart-card h3 {
            margin: 0 0 20px 0;
            color: #00eaff;
            font-size: 22px;
            font-weight: 700;
            text-align: center;
        }
        .chart-wrapper {
            position: relative;
            height: 300px;
            width: 100%;
        }
        .section-title {
            text-align: center;
            font-size: 32px;
            font-weight: 700;
            color: #00eaff;
            margin: 50px 0 30px 0;
            text-shadow: 0 0 20px rgba(0,234,255,0.5);
        }
        .expenses-section {
            margin-top: 50px;
        }
        .loading {
            text-align: center;
            color: #dcdcdc;
            padding: 40px;
            font-size: 18px;
        }
    </style>
</head>
<body>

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

<div class="dashboard-container">
    <div class="stats-container">
        <div class="stat-card">
            <h3>Total Expenses</h3>
            <%
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                Connection con = DriverManager.getConnection(url, dbUser, dbPassword);
                
                PreparedStatement pstmt = con.prepareStatement("SELECT COALESCE(SUM(amount), 0) as total, COUNT(*) as count FROM expenses WHERE user_id = ?");
                pstmt.setInt(1, userId);
                ResultSet rs = pstmt.executeQuery();
                
                if(rs.next()) {
                    totalExpenses = rs.getDouble("total");
                    expenseCount = rs.getInt("count");
                }
                con.close();
            } catch(Exception e) {
                out.println("Error: " + e.getMessage());
            }
            %>
            <p class="amount">₹<%= String.format("%.2f", totalExpenses) %></p>
        </div>
        <div class="stat-card">
            <h3>Total Transactions</h3>
            <p class="amount" style="color: #4ecdc4;"><%= expenseCount %></p>
        </div>
        <div class="stat-card">
            <h3>Average per Transaction</h3>
            <p class="amount" style="color: #ffe66d;">
                ₹<%= expenseCount > 0 ? String.format("%.2f", totalExpenses / expenseCount) : "0.00" %>
            </p>
        </div>
    </div>

    <h2 class="section-title">📊 Visual Analytics</h2>
    
    <div class="charts-container">
        <!-- Pie Chart - Category-wise Spending -->
        <div class="chart-card">
            <h3>💰 Category Distribution</h3>
            <div class="chart-wrapper">
                <canvas id="pieChart"></canvas>
            </div>
        </div>

        <!-- Line Chart - Daily Trend -->
        <div class="chart-card">
            <h3>📈 Spending Trend (Last 30 Days)</h3>
            <div class="chart-wrapper">
                <canvas id="lineChart"></canvas>
            </div>
        </div>

        <!-- Bar Chart - Top Categories -->
        <div class="chart-card" style="grid-column: 1 / -1;">
            <h3>🏆 Top Spending Categories</h3>
            <div class="chart-wrapper" style="height: 350px;">
                <canvas id="barChart"></canvas>
            </div>
        </div>
    </div>

    <!-- Goals Section -->
    <div style="margin: 50px 0;">
        <h2 class="section-title"><i class="fas fa-bullseye"></i> Your Goals & Savings</h2>
        <div class="goals-preview" style="display: grid; grid-template-columns: repeat(auto-fill, minmax(300px, 1fr)); gap: 20px; margin-top: 30px;">
            <%
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                Connection con = DriverManager.getConnection(url, dbUser, dbPassword);
                PreparedStatement goalStmt = con.prepareStatement("SELECT * FROM goals WHERE user_id = ? ORDER BY created_at DESC LIMIT 3");
                goalStmt.setInt(1, userId);
                ResultSet goalRs = goalStmt.executeQuery();
                
                int goalCount = 0;
                while(goalRs.next()) {
                    goalCount++;
                    int goalId = goalRs.getInt("id");
                    String goalName = goalRs.getString("goal_name");
                    double targetAmount = goalRs.getDouble("target_amount");
                    double currentAmount = goalRs.getDouble("current_amount");
                    double progress = targetAmount > 0 ? (currentAmount / targetAmount) * 100 : 0;
                    if(progress > 100) progress = 100;
                    double remaining = targetAmount - currentAmount;
                    if(remaining < 0) remaining = 0;
            %>
            <div class="card fade-in">
                <div style="display: flex; justify-content: space-between; align-items: start; margin-bottom: 15px;">
                    <h3 style="color: #00eaff; font-size: 20px; margin: 0;"><i class="fas fa-bullseye"></i> <%= goalName %></h3>
                </div>
                <div style="margin: 15px 0;">
                    <div style="display: flex; justify-content: space-between; font-size: 14px; color: rgba(255,255,255,0.8); margin-bottom: 8px;">
                        <span>₹<%= String.format("%.2f", currentAmount) %> / ₹<%= String.format("%.2f", targetAmount) %></span>
                        <span style="color: #00eaff; font-weight: 700;"><%= String.format("%.1f", progress) %>%</span>
                    </div>
                    <div style="width: 100%; height: 10px; background: rgba(255,255,255,0.1); border-radius: 10px; overflow: hidden;">
                        <div class="goal-progress-bar" data-progress="<%= progress %>" style="height: 100%; background: linear-gradient(90deg, #00eaff, #4ecdc4); transition: width 0.6s ease; border-radius: 10px;"></div>
                    </div>
                </div>
                <div style="text-align: center; margin-top: 15px;">
                    <a href="goals.jsp" class="btn-secondary" style="text-decoration: none; display: inline-block;">
                        <i class="fas fa-arrow-right"></i> View All Goals
                    </a>
                </div>
            </div>
            <%
                }
                if(goalCount == 0) {
            %>
            <div class="card" style="grid-column: 1 / -1; text-align: center; padding: 40px;">
                <i class="fas fa-bullseye" style="font-size: 48px; color: rgba(255,255,255,0.3); margin-bottom: 20px;"></i>
                <h3 style="color: rgba(255,255,255,0.8); margin-bottom: 10px;">No goals yet!</h3>
                <p style="color: rgba(255,255,255,0.6); margin-bottom: 20px;">Start tracking your savings by creating a financial goal.</p>
                <a href="goals.jsp" class="btn-primary" style="text-decoration: none; display: inline-block; width: auto; padding: 12px 30px;">
                    <i class="fas fa-plus-circle"></i> Create Your First Goal
                </a>
            </div>
            <%
                } else if(goalCount < 3) {
            %>
            <div class="card fade-in" style="display: flex; align-items: center; justify-content: center; border: 2px dashed rgba(255,255,255,0.3);">
                <a href="goals.jsp" style="text-decoration: none; color: #00eaff; text-align: center;">
                    <i class="fas fa-plus-circle" style="font-size: 32px; margin-bottom: 10px; display: block;"></i>
                    <div style="font-weight: 600;">Create New Goal</div>
                </a>
            </div>
            <%
                }
                con.close();
            } catch(Exception e) {
                // Silently fail for goals preview
            }
            %>
        </div>
    </div>

    <div class="expenses-section">
        <h2 class="section-title"><i class="fas fa-list"></i> Your Expenses</h2>

        <table>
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
                Connection con = DriverManager.getConnection(url, dbUser, dbPassword);

                PreparedStatement pstmt = con.prepareStatement("SELECT * FROM expenses WHERE user_id = ? ORDER BY date DESC");
                pstmt.setInt(1, userId);
                ResultSet rs = pstmt.executeQuery();

                boolean hasExpenses = false;
                while(rs.next()) {
                    hasExpenses = true;
            %>
            <tr>
                <td><%= rs.getInt("id") %></td>
                <td><%= rs.getString("title") %></td>
                <td>₹<%= String.format("%.2f", rs.getDouble("amount")) %></td>
                <td><%= rs.getString("category") %></td>
                <td><%= rs.getString("date") %></td>
            </tr>
            <%
                }
                
                if(!hasExpenses) {
            %>
            <tr>
                <td colspan="5" style="text-align: center; padding: 30px; color: #dcdcdc;">
                    No expenses found. <a href="addexpense.jsp" style="color: #00eaff;">Add your first expense</a>
                </td>
            </tr>
            <%
                }
                con.close();
            } catch(Exception e) {
                out.println("<tr><td colspan='5' style='color: #ff4757;'>Error: " + e.getMessage() + "</td></tr>");
            }
            %>
        </table>
    </div>
</div>

<script>
// Chart configurations with premium styling
const chartOptions = {
    responsive: true,
    maintainAspectRatio: false,
    plugins: {
        legend: {
            labels: {
                color: '#dcdcdc',
                font: {
                    family: 'Poppins',
                    size: 12,
                    weight: '600'
                }
            }
        },
        tooltip: {
            backgroundColor: 'rgba(0, 0, 0, 0.8)',
            titleColor: '#00eaff',
            bodyColor: '#ffffff',
            borderColor: '#00eaff',
            borderWidth: 1,
            padding: 12,
            titleFont: {
                family: 'Poppins',
                size: 14,
                weight: '700'
            },
            bodyFont: {
                family: 'Poppins',
                size: 13
            },
            callbacks: {
                label: function(context) {
                    return '₹' + context.parsed.y.toFixed(2);
                }
            }
        }
    }
};

// Fetch and render Pie Chart
fetch('chart-data.jsp?type=category')
    .then(response => response.json())
    .then(data => {
        if(data.labels && data.labels.length > 0) {
            new Chart(document.getElementById('pieChart'), {
                type: 'pie',
                data: {
                    labels: data.labels,
                    datasets: [{
                        data: data.data,
                        backgroundColor: data.colors,
                        borderColor: 'rgba(255, 255, 255, 0.2)',
                        borderWidth: 2,
                        hoverOffset: 10
                    }]
                },
                options: {
                    ...chartOptions,
                    plugins: {
                        ...chartOptions.plugins,
                        legend: {
                            ...chartOptions.plugins.legend,
                            position: 'right'
                        }
                    }
                }
            });
        } else {
            document.getElementById('pieChart').parentElement.innerHTML = '<div class="loading">No category data available</div>';
        }
    })
    .catch(error => {
        console.error('Error loading pie chart:', error);
        document.getElementById('pieChart').parentElement.innerHTML = '<div class="loading">Error loading chart</div>';
    });

// Fetch and render Line Chart
fetch('chart-data.jsp?type=trend')
    .then(response => response.json())
    .then(data => {
        if(data.labels && data.labels.length > 0) {
            new Chart(document.getElementById('lineChart'), {
                type: 'line',
                data: {
                    labels: data.labels,
                    datasets: [{
                        label: 'Daily Spending',
                        data: data.data,
                        borderColor: '#00eaff',
                        backgroundColor: 'rgba(0, 234, 255, 0.1)',
                        borderWidth: 3,
                        fill: true,
                        tension: 0.4,
                        pointRadius: 5,
                        pointHoverRadius: 8,
                        pointBackgroundColor: '#00eaff',
                        pointBorderColor: '#ffffff',
                        pointBorderWidth: 2
                    }]
                },
                options: {
                    ...chartOptions,
                    scales: {
                        y: {
                            beginAtZero: true,
                            ticks: {
                                color: '#dcdcdc',
                                font: {
                                    family: 'Poppins',
                                    size: 11
                                },
                                callback: function(value) {
                                    return '₹' + value.toFixed(0);
                                }
                            },
                            grid: {
                                color: 'rgba(255, 255, 255, 0.1)'
                            }
                        },
                        x: {
                            ticks: {
                                color: '#dcdcdc',
                                font: {
                                    family: 'Poppins',
                                    size: 11
                                },
                                maxRotation: 45,
                                minRotation: 45
                            },
                            grid: {
                                color: 'rgba(255, 255, 255, 0.1)'
                            }
                        }
                    }
                }
            });
        } else {
            document.getElementById('lineChart').parentElement.innerHTML = '<div class="loading">No trend data available</div>';
        }
    })
    .catch(error => {
        console.error('Error loading line chart:', error);
        document.getElementById('lineChart').parentElement.innerHTML = '<div class="loading">Error loading chart</div>';
    });

// Fetch and render Bar Chart
fetch('chart-data.jsp?type=top')
    .then(response => response.json())
    .then(data => {
        if(data.labels && data.labels.length > 0) {
            new Chart(document.getElementById('barChart'), {
                type: 'bar',
                data: {
                    labels: data.labels,
                    datasets: [{
                        label: 'Amount Spent',
                        data: data.data,
                        backgroundColor: 'rgba(0, 234, 255, 0.6)',
                        borderColor: '#00eaff',
                        borderWidth: 2,
                        borderRadius: 8,
                        borderSkipped: false
                    }]
                },
                options: {
                    ...chartOptions,
                    scales: {
                        y: {
                            beginAtZero: true,
                            ticks: {
                                color: '#dcdcdc',
                                font: {
                                    family: 'Poppins',
                                    size: 11
                                },
                                callback: function(value) {
                                    return '₹' + value.toFixed(0);
                                }
                            },
                            grid: {
                                color: 'rgba(255, 255, 255, 0.1)'
                            }
                        },
                        x: {
                            ticks: {
                                color: '#dcdcdc',
                                font: {
                                    family: 'Poppins',
                                    size: 11
                                }
                            },
                            grid: {
                                display: false
                            }
                        }
                    }
                }
            });
        } else {
            document.getElementById('barChart').parentElement.innerHTML = '<div class="loading">No category data available</div>';
        }
    })
    .catch(error => {
        console.error('Error loading bar chart:', error);
        document.getElementById('barChart').parentElement.innerHTML = '<div class="loading">Error loading chart</div>';
    });

// Set goal progress bar widths
document.addEventListener('DOMContentLoaded', function() {
    const progressBars = document.querySelectorAll('.goal-progress-bar[data-progress]');
    progressBars.forEach(function(bar) {
        const progress = parseFloat(bar.getAttribute('data-progress'));
        bar.style.width = progress + '%';
    });
});
</script>

</body>
</html>
