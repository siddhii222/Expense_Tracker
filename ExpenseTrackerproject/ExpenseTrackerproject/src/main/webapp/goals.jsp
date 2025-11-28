<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.time.LocalDate" %>
<%@ page import="java.time.temporal.ChronoUnit" %>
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

String message = "";
String messageType = "";

// Handle goal deletion
String deleteId = request.getParameter("delete");
if(deleteId != null) {
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection(url, dbUser, dbPassword);
        PreparedStatement pstmt = con.prepareStatement("DELETE FROM goals WHERE id = ? AND user_id = ?");
        pstmt.setInt(1, Integer.parseInt(deleteId));
        pstmt.setInt(2, userId);
        int rows = pstmt.executeUpdate();
        if(rows > 0) {
            message = "Goal deleted successfully!";
            messageType = "success";
        }
        con.close();
    } catch(Exception e) {
        message = "Error deleting goal: " + e.getMessage();
        messageType = "error";
    }
}

// Handle goal update (add savings)
String updateId = request.getParameter("update_id");
String addAmount = request.getParameter("add_amount");
if(updateId != null && addAmount != null) {
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection(url, dbUser, dbPassword);
        PreparedStatement pstmt = con.prepareStatement("UPDATE goals SET current_amount = current_amount + ? WHERE id = ? AND user_id = ?");
        pstmt.setDouble(1, Double.parseDouble(addAmount));
        pstmt.setInt(2, Integer.parseInt(updateId));
        pstmt.setInt(3, userId);
        int rows = pstmt.executeUpdate();
        if(rows > 0) {
            message = "Savings updated successfully!";
            messageType = "success";
        }
        con.close();
    } catch(Exception e) {
        message = "Error updating goal: " + e.getMessage();
        messageType = "error";
    }
}

// Messages passed via redirect (e.g., after adding a goal)
String successParam = request.getParameter("success");
String errorParam = request.getParameter("error");
if(message.isEmpty() && successParam != null) {
    message = successParam;
    messageType = "success";
}
if(message.isEmpty() && errorParam != null) {
    message = errorParam;
    messageType = "error";
}
%>
<html>
<head>
    <title>Goals & Savings Tracker | Expense Tracker</title>
    <link rel="stylesheet" href="style.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;600;700;800&display=swap" rel="stylesheet">
    <style>
        .goals-container {
            max-width: 1400px;
            margin: 0 auto;
            padding: 30px 20px;
        }
        .page-header {
            text-align: center;
            margin: 40px 0;
        }
        .page-header h1 {
            font-size: 42px;
            font-weight: 800;
            background: linear-gradient(135deg, #00eaff, #4ecdc4, #ffe66d);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            margin-bottom: 10px;
        }
        .page-header p {
            color: rgba(255, 255, 255, 0.7);
            font-size: 18px;
        }
        .add-goal-section {
            margin-bottom: 50px;
        }
        .goals-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(350px, 1fr));
            gap: 25px;
            margin-top: 30px;
        }
        .goal-card {
            background: rgba(255, 255, 255, 0.08);
            backdrop-filter: blur(20px);
            border-radius: 20px;
            padding: 30px;
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.3);
            border: 1px solid rgba(255, 255, 255, 0.1);
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
            position: relative;
            overflow: hidden;
        }
        .goal-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 4px;
            background: linear-gradient(90deg, #00eaff, #4ecdc4, #ffe66d);
        }
        .goal-card:hover {
            transform: translateY(-8px);
            box-shadow: 0 16px 48px rgba(0, 234, 255, 0.3);
        }
        .goal-header {
            display: flex;
            justify-content: space-between;
            align-items: start;
            margin-bottom: 20px;
        }
        .goal-name {
            font-size: 24px;
            font-weight: 700;
            color: #00eaff;
            margin-bottom: 5px;
        }
        .goal-description {
            color: rgba(255, 255, 255, 0.7);
            font-size: 14px;
            margin-bottom: 15px;
        }
        .progress-section {
            margin: 20px 0;
        }
        .progress-info {
            display: flex;
            justify-content: space-between;
            margin-bottom: 10px;
            font-size: 14px;
            color: rgba(255, 255, 255, 0.8);
        }
        .progress-bar-container {
            width: 100%;
            height: 12px;
            background: rgba(255, 255, 255, 0.1);
            border-radius: 10px;
            overflow: hidden;
            margin-bottom: 15px;
        }
        .progress-bar {
            height: 100%;
            background: linear-gradient(90deg, #00eaff, #4ecdc4);
            border-radius: 10px;
            transition: width 0.6s ease;
            box-shadow: 0 0 20px rgba(0, 234, 255, 0.5);
        }
        .goal-stats {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 15px;
            margin: 20px 0;
        }
        .stat-item {
            text-align: center;
            padding: 15px;
            background: rgba(255, 255, 255, 0.05);
            border-radius: 12px;
        }
        .stat-item .label {
            font-size: 12px;
            color: rgba(255, 255, 255, 0.6);
            margin-bottom: 5px;
        }
        .stat-item .value {
            font-size: 20px;
            font-weight: 700;
            color: #00eaff;
        }
        .goal-actions {
            display: flex;
            gap: 10px;
            margin-top: 20px;
        }
        .btn-add-savings {
            flex: 1;
            padding: 12px;
            background: linear-gradient(135deg, #2ecc71, #4ecdc4);
            color: white;
            border: none;
            border-radius: 10px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        .btn-add-savings:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 15px rgba(46, 204, 113, 0.4);
        }
        .btn-delete-goal {
            padding: 12px 20px;
            background: linear-gradient(135deg, #ff4757, #ff6b6b);
            color: white;
            border: none;
            border-radius: 10px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        .btn-delete-goal:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 15px rgba(255, 71, 87, 0.4);
        }
        .message {
            padding: 15px 20px;
            border-radius: 12px;
            margin-bottom: 20px;
            text-align: center;
            font-weight: 600;
        }
        .message.success {
            background: rgba(46, 204, 113, 0.2);
            color: #2ecc71;
            border: 1px solid rgba(46, 204, 113, 0.3);
        }
        .message.error {
            background: rgba(255, 71, 87, 0.2);
            color: #ff4757;
            border: 1px solid rgba(255, 71, 87, 0.3);
        }
        .modal {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0, 0, 0, 0.8);
            backdrop-filter: blur(5px);
            z-index: 2000;
            align-items: center;
            justify-content: center;
        }
        .modal-content {
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(20px);
            border-radius: 20px;
            padding: 30px;
            max-width: 400px;
            width: 90%;
            border: 1px solid rgba(255, 255, 255, 0.2);
        }
        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: rgba(255, 255, 255, 0.6);
        }
        .empty-state i {
            font-size: 64px;
            margin-bottom: 20px;
            color: rgba(255, 255, 255, 0.3);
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

<div class="goals-container">
    <div class="page-header">
        <h1><i class="fas fa-bullseye"></i> Goals & Savings Tracker</h1>
        <p>Set financial goals and track your progress towards achieving them</p>
    </div>

    <% if(!message.equals("")) { %>
        <div class="message <%= messageType %>">
            <i class="fas fa-<%= messageType.equals("success") ? "check-circle" : "exclamation-circle" %>"></i> <%= message %>
        </div>
    <% } %>

    <div class="add-goal-section">
        <div class="glass-card">
            <h2><i class="fas fa-plus-circle"></i> Create New Goal</h2>
            <form method="post" action="addgoal.jsp">
                <div class="input-group">
                    <input type="text" name="goal_name" required>
                    <label><i class="fas fa-tag"></i> Goal Name (e.g., Buy iPhone)</label>
                </div>

                <div class="input-group">
                    <input type="number" name="target_amount" step="0.01" required>
                    <label><i class="fas fa-rupee-sign"></i> Target Amount</label>
                </div>

                <div class="input-group">
                    <input type="date" name="target_date">
                    <label><i class="fas fa-calendar"></i> Target Date (Optional)</label>
                </div>

                <div class="input-group">
                    <textarea name="description" rows="3"></textarea>
                    <label><i class="fas fa-align-left"></i> Description (Optional)</label>
                </div>

                <button class="btn-primary" type="submit"><i class="fas fa-save"></i> Create Goal</button>
            </form>
        </div>
    </div>

    <h2 style="text-align: center; margin: 40px 0 20px 0; color: #00eaff; font-size: 32px;">
        <i class="fas fa-list"></i> Your Goals
    </h2>

    <div class="goals-grid">
        <%
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection(url, dbUser, dbPassword);
            PreparedStatement pstmt = con.prepareStatement("SELECT * FROM goals WHERE user_id = ? ORDER BY created_at DESC");
            pstmt.setInt(1, userId);
            ResultSet rs = pstmt.executeQuery();

            boolean hasGoals = false;
            while(rs.next()) {
                hasGoals = true;
                int goalId = rs.getInt("id");
                String goalName = rs.getString("goal_name");
                double targetAmount = rs.getDouble("target_amount");
                double currentAmount = rs.getDouble("current_amount");
                String targetDateStr = rs.getString("target_date");
                String description = rs.getString("description");
                
                double progress = targetAmount > 0 ? (currentAmount / targetAmount) * 100 : 0;
                if(progress > 100) progress = 100;
                
                double remaining = targetAmount - currentAmount;
                if(remaining < 0) remaining = 0;
                
                long daysRemaining = 0;
                String daysText = "No deadline";
                if(targetDateStr != null && !targetDateStr.isEmpty()) {
                    try {
                        LocalDate targetDate = LocalDate.parse(targetDateStr);
                        LocalDate today = LocalDate.now();
                        daysRemaining = ChronoUnit.DAYS.between(today, targetDate);
                        if(daysRemaining > 0) {
                            daysText = daysRemaining + " days left";
                        } else if(daysRemaining == 0) {
                            daysText = "Today!";
                        } else {
                            daysText = Math.abs(daysRemaining) + " days overdue";
                        }
                    } catch(Exception e) {
                        daysText = "Invalid date";
                    }
                }
                
                double dailyNeeded = 0;
                double weeklyNeeded = 0;
                if(daysRemaining > 0 && remaining > 0) {
                    dailyNeeded = remaining / daysRemaining;
                    weeklyNeeded = dailyNeeded * 7;
                }
        %>
        <div class="goal-card fade-in">
            <div class="goal-header">
                <div>
                    <div class="goal-name"><i class="fas fa-bullseye"></i> <%= goalName %></div>
                    <% if(description != null && !description.isEmpty()) { %>
                        <div class="goal-description"><%= description %></div>
                    <% } %>
                </div>
            </div>

            <div class="progress-section">
                <div class="progress-info">
                    <span><i class="fas fa-rupee-sign"></i> <%= String.format("%.2f", currentAmount) %> / <%= String.format("%.2f", targetAmount) %></span>
                    <span style="color: #00eaff; font-weight: 700;"><%= String.format("%.1f", progress) %>%</span>
                </div>
                <div class="progress-bar-container">
                    <div class="progress-bar" data-progress="<%= progress %>"></div>
                </div>
            </div>

            <div class="goal-stats">
                <div class="stat-item">
                    <div class="label"><i class="fas fa-wallet"></i> Remaining</div>
                    <div class="value">₹<%= String.format("%.2f", remaining) %></div>
                </div>
                <div class="stat-item">
                    <div class="label"><i class="fas fa-calendar-alt"></i> Deadline</div>
                    <div class="value" style="font-size: 14px;"><%= daysText %></div>
                </div>
            </div>

            <% if(daysRemaining > 0 && remaining > 0) { %>
            <div style="background: rgba(0, 234, 255, 0.1); padding: 15px; border-radius: 12px; margin: 15px 0;">
                <div style="font-size: 12px; color: rgba(255, 255, 255, 0.7); margin-bottom: 8px;">
                    <i class="fas fa-calculator"></i> Savings Needed:
                </div>
                <div style="display: flex; justify-content: space-between; font-size: 14px;">
                    <span><i class="fas fa-calendar-day"></i> Daily: <strong style="color: #00eaff;">₹<%= String.format("%.2f", dailyNeeded) %></strong></span>
                    <span><i class="fas fa-calendar-week"></i> Weekly: <strong style="color: #4ecdc4;">₹<%= String.format("%.2f", weeklyNeeded) %></strong></span>
                </div>
            </div>
            <% } %>

            <div class="goal-actions">
                <button class="btn-add-savings" data-goal-id="<%= goalId %>" data-goal-name="<%= goalName %>">
                    <i class="fas fa-plus"></i> Add Savings
                </button>
                <a href="goals.jsp?delete=<%= goalId %>" class="btn-delete-goal" onclick="return confirm('Are you sure you want to delete this goal?')">
                    <i class="fas fa-trash"></i>
                </a>
            </div>
        </div>
        <%
            }
            
            if(!hasGoals) {
        %>
        <div class="empty-state" style="grid-column: 1 / -1;">
            <i class="fas fa-bullseye"></i>
            <h3 style="color: rgba(255, 255, 255, 0.8); margin: 20px 0;">No goals yet!</h3>
            <p>Create your first financial goal above to start tracking your savings progress.</p>
        </div>
        <%
            }
            con.close();
        } catch(Exception e) {
            out.println("<div class='message error'>Error loading goals: " + e.getMessage() + "</div>");
        }
        %>
    </div>
</div>

<!-- Add Savings Modal -->
<div id="addSavingsModal" class="modal">
    <div class="modal-content">
        <h2 style="margin-bottom: 20px; color: #00eaff;"><i class="fas fa-plus-circle"></i> Add Savings</h2>
        <form method="post" action="goals.jsp" id="addSavingsForm">
            <input type="hidden" name="update_id" id="modal_goal_id">
            <div class="input-group">
                <input type="number" name="add_amount" step="0.01" required>
                <label><i class="fas fa-rupee-sign"></i> Amount to Add</label>
            </div>
            <div style="display: flex; gap: 10px; margin-top: 20px;">
                <button type="submit" class="btn-primary" style="flex: 1;"><i class="fas fa-save"></i> Save</button>
                <button type="button" class="btn-secondary" onclick="closeAddSavingsModal()" style="flex: 1;">Cancel</button>
            </div>
        </form>
    </div>
</div>

<script>
function openAddSavingsModal(goalId, goalName) {
    document.getElementById('modal_goal_id').value = goalId;
    document.getElementById('addSavingsModal').style.display = 'flex';
}

function closeAddSavingsModal() {
    document.getElementById('addSavingsModal').style.display = 'none';
    document.getElementById('addSavingsForm').reset();
}

// Close modal on outside click
document.getElementById('addSavingsModal').addEventListener('click', function(e) {
    if(e.target === this) {
        closeAddSavingsModal();
    }
});

// Add event listeners to all "Add Savings" buttons and set progress bar widths
document.addEventListener('DOMContentLoaded', function() {
    // Set progress bar widths
    const progressBars = document.querySelectorAll('.progress-bar[data-progress]');
    progressBars.forEach(function(bar) {
        const progress = parseFloat(bar.getAttribute('data-progress'));
        bar.style.width = progress + '%';
    });
    
    // Add event listeners to "Add Savings" buttons
    const addSavingsButtons = document.querySelectorAll('.btn-add-savings[data-goal-id]');
    addSavingsButtons.forEach(function(button) {
        button.addEventListener('click', function() {
            const goalId = this.getAttribute('data-goal-id');
            const goalName = this.getAttribute('data-goal-name');
            openAddSavingsModal(goalId, goalName);
        });
    });
});
</script>

</body>
</html>

