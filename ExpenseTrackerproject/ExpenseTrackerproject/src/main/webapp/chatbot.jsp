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

// Fetch user's expense summary for context
String url = "jdbc:mysql://localhost:3306/expense_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
String dbUser = "root";
String dbPassword = "admin";

String expenseSummary = "";
String goalsSummary = "";
double totalExpenses = 0.0;
int expenseCount = 0;
String topCategory = "";
double topCategoryAmount = 0.0;

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    Connection con = DriverManager.getConnection(url, dbUser, dbPassword);
    
    // Get total expenses
    PreparedStatement pstmt = con.prepareStatement("SELECT COALESCE(SUM(amount), 0) as total, COUNT(*) as count FROM expenses WHERE user_id = ?");
    pstmt.setInt(1, userId);
    ResultSet rs = pstmt.executeQuery();
    
    if(rs.next()) {
        totalExpenses = rs.getDouble("total");
        expenseCount = rs.getInt("count");
    }
    
    // Get top category
    PreparedStatement catStmt = con.prepareStatement("SELECT category, SUM(amount) as cat_total FROM expenses WHERE user_id = ? GROUP BY category ORDER BY cat_total DESC LIMIT 1");
    catStmt.setInt(1, userId);
    ResultSet catRs = catStmt.executeQuery();
    
    if(catRs.next()) {
        topCategory = catRs.getString("category");
        topCategoryAmount = catRs.getDouble("cat_total");
    }
    
    // Get recent expenses for context
    PreparedStatement recentStmt = con.prepareStatement("SELECT title, amount, category, date FROM expenses WHERE user_id = ? ORDER BY date DESC LIMIT 10");
    recentStmt.setInt(1, userId);
    ResultSet recentRs = recentStmt.executeQuery();
    
    StringBuilder expenseList = new StringBuilder();
    while(recentRs.next()) {
        expenseList.append(recentRs.getString("title"))
                   .append(" (₹").append(String.format("%.2f", recentRs.getDouble("amount")))
                   .append(") - ").append(recentRs.getString("category"))
                   .append(" on ").append(recentRs.getString("date")).append("; ");
    }
    
    expenseSummary = "User has spent a total of ₹" + String.format("%.2f", totalExpenses) + 
                     " across " + expenseCount + " expenses. " +
                     (topCategory.isEmpty() ? "" : "Top spending category is " + topCategory + " with ₹" + String.format("%.2f", topCategoryAmount) + ". ") +
                     "Recent expenses: " + expenseList.toString();
    
    // Get goals data
    PreparedStatement goalsStmt = con.prepareStatement("SELECT goal_name, target_amount, current_amount, target_date FROM goals WHERE user_id = ? ORDER BY created_at DESC");
    goalsStmt.setInt(1, userId);
    ResultSet goalsRs = goalsStmt.executeQuery();
    
    StringBuilder goalsList = new StringBuilder();
    int goalCount = 0;
    while(goalsRs.next()) {
        goalCount++;
        String goalName = goalsRs.getString("goal_name");
        double targetAmount = goalsRs.getDouble("target_amount");
        double currentAmount = goalsRs.getDouble("current_amount");
        String targetDate = goalsRs.getString("target_date");
        double remaining = targetAmount - currentAmount;
        double progress = targetAmount > 0 ? (currentAmount / targetAmount) * 100 : 0;
        
        goalsList.append("Goal ").append(goalCount).append(": ").append(goalName)
                 .append(" - Target: ₹").append(String.format("%.2f", targetAmount))
                 .append(", Saved: ₹").append(String.format("%.2f", currentAmount))
                 .append(", Remaining: ₹").append(String.format("%.2f", remaining))
                 .append(", Progress: ").append(String.format("%.1f", progress)).append("%");
        if(targetDate != null && !targetDate.isEmpty()) {
            goalsList.append(", Deadline: ").append(targetDate);
        }
        goalsList.append("; ");
    }
    
    if(goalCount > 0) {
        goalsSummary = "User has " + goalCount + " financial goal(s): " + goalsList.toString();
    } else {
        goalsSummary = "User has no financial goals set yet.";
    }
    
    con.close();
} catch(Exception e) {
    expenseSummary = "Unable to load expense data: " + e.getMessage();
    goalsSummary = "Unable to load goals data: " + e.getMessage();
}
%>
<html>
<head>
    <title>AI Expense Advisor | Expense Tracker</title>
    <link rel="stylesheet" href="style.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;600;700;800&display=swap" rel="stylesheet">
    <style>
        .chatbot-container {
            max-width: 1000px;
            margin: 30px auto;
            padding: 20px;
        }
        .chat-header {
            background: rgba(255,255,255,0.08);
            backdrop-filter: blur(20px) saturate(180%);
            border-radius: 20px;
            padding: 30px;
            margin-bottom: 25px;
            text-align: center;
            border: 1px solid rgba(255,255,255,0.1);
            box-shadow: 0 8px 32px rgba(0,0,0,0.3);
            position: relative;
            overflow: hidden;
        }
        .chat-header::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 4px;
            background: linear-gradient(90deg, #00eaff, #4ecdc4, #ffe66d);
        }
        .chat-header h2 {
            margin: 0;
            font-size: 32px;
            font-weight: 800;
            background: linear-gradient(135deg, #00eaff, #4ecdc4);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }
        .chat-header p {
            margin: 15px 0 0 0;
            color: rgba(255,255,255,0.8);
            font-size: 16px;
        }
        .chat-messages {
            background: rgba(255,255,255,0.08);
            backdrop-filter: blur(20px) saturate(180%);
            border-radius: 20px;
            padding: 25px;
            height: 550px;
            overflow-y: auto;
            margin-bottom: 25px;
            display: flex;
            flex-direction: column;
            gap: 18px;
            border: 1px solid rgba(255,255,255,0.1);
            box-shadow: 0 8px 32px rgba(0,0,0,0.3);
        }
        .message {
            padding: 12px 18px;
            border-radius: 12px;
            max-width: 75%;
            word-wrap: break-word;
            animation: fadeIn 0.3s ease-in;
        }
        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(10px); }
            to { opacity: 1; transform: translateY(0); }
        }
        .message.user {
            background: linear-gradient(135deg, #00eaff, #4ecdc4);
            color: #0a0e27;
            align-self: flex-end;
            margin-left: auto;
            box-shadow: 0 4px 15px rgba(0,234,255,0.3);
        }
        .message.bot {
            background: rgba(255,255,255,0.12);
            backdrop-filter: blur(10px);
            color: white;
            align-self: flex-start;
            border: 1px solid rgba(255,255,255,0.1);
        }
        .chat-input-container {
            display: flex;
            gap: 10px;
        }
        .chat-input {
            flex: 1;
            padding: 16px 20px;
            border-radius: 15px;
            border: 2px solid rgba(255,255,255,0.2);
            background: rgba(255,255,255,0.08);
            backdrop-filter: blur(10px);
            color: white;
            font-size: 16px;
            font-family: 'Poppins', sans-serif;
            outline: none;
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        }
        .chat-input::placeholder {
            color: rgba(255,255,255,0.5);
        }
        .chat-input:focus {
            border-color: #00eaff;
            background: rgba(255,255,255,0.12);
            box-shadow: 0 0 20px rgba(0,234,255,0.3);
            transform: translateY(-2px);
        }
        .send-btn {
            padding: 16px 35px;
            background: linear-gradient(135deg, #00eaff, #4ecdc4);
            color: #0a0e27;
            border: none;
            border-radius: 15px;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
            font-size: 16px;
            box-shadow: 0 4px 15px rgba(0,234,255,0.4);
        }
        .send-btn:hover {
            transform: translateY(-3px);
            box-shadow: 0 8px 25px rgba(0,234,255,0.6);
        }
        .send-btn:active {
            transform: translateY(-1px);
        }
        .send-btn:disabled {
            background: #666;
            cursor: not-allowed;
        }
        .loading {
            display: inline-block;
            width: 20px;
            height: 20px;
            border: 3px solid rgba(255,255,255,0.3);
            border-radius: 50%;
            border-top-color: #00eaff;
            animation: spin 1s ease-in-out infinite;
        }
        @keyframes spin {
            to { transform: rotate(360deg); }
        }
        .quick-questions {
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
            margin-bottom: 15px;
        }
        .quick-question-btn {
            padding: 10px 18px;
            background: rgba(255,255,255,0.08);
            color: white;
            border: 1px solid rgba(255,255,255,0.2);
            border-radius: 25px;
            cursor: pointer;
            font-size: 13px;
            font-weight: 600;
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
            backdrop-filter: blur(10px);
        }
        .quick-question-btn:hover {
            background: linear-gradient(135deg, rgba(0,234,255,0.2), rgba(78,205,196,0.2));
            border-color: #00eaff;
            transform: translateY(-2px);
            box-shadow: 0 4px 15px rgba(0,234,255,0.3);
        }
        .quick-question-btn i {
            margin-right: 6px;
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

<div class="chatbot-container">
    <div class="chat-header">
        <h2>🤖 AI Expense Advisor</h2>
        <p>Get personalized advice on how to reduce your spending based on your expense history</p>
    </div>

    <div class="chat-messages" id="chatMessages">
        <div class="message bot">
            <strong><i class="fas fa-robot"></i> AI Advisor:</strong> Hello! I'm your AI Expense Advisor. I've analyzed your spending patterns and financial goals, and I'm here to help you save money and achieve your targets. 
            <br><br><i class="fas fa-wallet"></i> <strong>Expenses:</strong> You've spent <strong>₹<%= String.format("%.2f", totalExpenses) %></strong> across <strong><%= expenseCount %></strong> expenses<% if(!topCategory.isEmpty()) { %>. Your top spending category is <strong><%= topCategory %></strong> with ₹<%= String.format("%.2f", topCategoryAmount) %><% } %>.
            <br><br><i class="fas fa-bullseye"></i> <strong>Goals:</strong> I can see your financial goals and help you track progress, calculate savings needed, and provide personalized advice to reach them faster.
            <br><br>Ask me anything about your expenses, goals, or how to reduce spending and save more!
        </div>
    </div>

    <div class="quick-questions">
        <button class="quick-question-btn" onclick="askQuestion('How can I reduce my spending?')"><i class="fas fa-chart-line"></i> How can I reduce my spending?</button>
        <button class="quick-question-btn" onclick="askQuestion('What are my biggest expense categories?')"><i class="fas fa-list"></i> What are my biggest expense categories?</button>
        <button class="quick-question-btn" onclick="askQuestion('Tell me about my goals and how I can achieve them faster')"><i class="fas fa-bullseye"></i> How can I achieve my goals faster?</button>
        <button class="quick-question-btn" onclick="askQuestion('Give me tips to save money for my goals')"><i class="fas fa-piggy-bank"></i> Tips to save for my goals</button>
        <button class="quick-question-btn" onclick="askQuestion('How much should I budget for each category?')"><i class="fas fa-calculator"></i> How much should I budget?</button>
        <button class="quick-question-btn" onclick="askQuestion('What is the status of my financial goals?')"><i class="fas fa-tasks"></i> Status of my goals</button>
    </div>

    <div class="chat-input-container">
        <input type="text" class="chat-input" id="userInput" placeholder="Ask me about your expenses..." onkeypress="handleKeyPress(event)">
        <button class="send-btn" id="sendBtn" onclick="sendMessage()">Send</button>
    </div>
</div>

<script>
const expenseContext = `<%= expenseSummary.replace("\"", "\\\"").replace("\n", " ") %>`;
const goalsContext = `<%= goalsSummary.replace("\"", "\\\"").replace("\n", " ") %>`;

function handleKeyPress(event) {
    if (event.key === 'Enter') {
        sendMessage();
    }
}

function askQuestion(question) {
    document.getElementById('userInput').value = question;
    sendMessage();
}

function sendMessage() {
    const input = document.getElementById('userInput');
    const message = input.value.trim();
    
    if (!message) return;
    
    // Add user message to chat
    addMessage(message, 'user');
    input.value = '';
    
    // Disable input and show loading
    const sendBtn = document.getElementById('sendBtn');
    sendBtn.disabled = true;
    sendBtn.innerHTML = '<span class="loading"></span>';
    
    // Show bot thinking message
    const thinkingId = addMessage('Thinking...', 'bot');
    
    // Send to API
    fetch('chatbot-api.jsp', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: 'message=' + encodeURIComponent(message) + '&context=' + encodeURIComponent(expenseContext) + '&goals=' + encodeURIComponent(goalsContext)
    })
    .then(response => response.text())
    .then(data => {
        // Remove thinking message
        const thinkingMsg = document.getElementById(thinkingId);
        if (thinkingMsg) thinkingMsg.remove();
        
        // Add bot response
        addMessage(data, 'bot');
        sendBtn.disabled = false;
        sendBtn.innerHTML = 'Send';
    })
    .catch(error => {
        // Remove thinking message
        const thinkingMsg = document.getElementById(thinkingId);
        if (thinkingMsg) thinkingMsg.remove();
        
        addMessage('Sorry, I encountered an error. Please try again.', 'bot');
        sendBtn.disabled = false;
        sendBtn.innerHTML = 'Send';
        console.error('Error:', error);
    });
}

function addMessage(text, type) {
    const messagesDiv = document.getElementById('chatMessages');
    const messageDiv = document.createElement('div');
    const messageId = 'msg-' + Date.now();
    messageDiv.id = messageId;
    messageDiv.className = 'message ' + type;
    
    if (type === 'bot') {
        messageDiv.innerHTML = '<strong>AI Advisor:</strong> ' + text.replace(/\n/g, '<br>');
    } else {
        messageDiv.textContent = text;
    }
    
    messagesDiv.appendChild(messageDiv);
    messagesDiv.scrollTop = messagesDiv.scrollHeight;
    
    return messageId;
}
</script>

</body>
</html>

