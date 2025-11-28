<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.io.*" %>
<%@ page import="java.net.*" %>
<%@ page import="java.util.*" %>
<%@ page import="com.google.gson.*" %>
<%@ page import="com.google.gson.reflect.TypeToken" %>

<%!
// Helper method to escape JSON strings
String escapeJson(String input) {
    if(input == null) return "";
    return input.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "\\r")
                .replace("\t", "\\t");
}

// Helper method to parse OpenAI API response using Gson
String parseOpenAIResponse(String jsonResponse) {
    try {
        Gson gson = new Gson();
        JsonObject jsonObject = gson.fromJson(jsonResponse, JsonObject.class);
        
        if(jsonObject.has("choices") && jsonObject.get("choices").isJsonArray()) {
            JsonArray choices = jsonObject.getAsJsonArray("choices");
            if(choices.size() > 0) {
                JsonObject firstChoice = choices.get(0).getAsJsonObject();
                if(firstChoice.has("message")) {
                    JsonObject message = firstChoice.getAsJsonObject("message");
                    if(message.has("content")) {
                        return message.get("content").getAsString();
                    }
                }
            }
        }
        return null;
    } catch(Exception e) {
        System.err.println("Error parsing OpenAI response: " + e.getMessage());
        e.printStackTrace();
        return null;
    }
}
%>

<%
// Check if user is logged in
if(session.getAttribute("userId") == null) {
    response.sendError(HttpServletResponse.SC_UNAUTHORIZED, "Not logged in");
    return;
}

String userMessage = request.getParameter("message");
String expenseContext = request.getParameter("context");
String goalsContext = request.getParameter("goals");

if(userMessage == null || userMessage.trim().isEmpty()) {
    out.print("Please provide a message.");
    return;
}

// OpenAI API endpoint
String apiUrl = "https://api.openai.com/v1/chat/completions";
String apiKey = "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";

// Build the prompt with expense and goals context
String systemPrompt = "You are a helpful financial advisor AI assistant. Analyze the user's expense data and financial goals. Provide personalized, practical advice on how to reduce spending, save money, and achieve their financial goals. Be specific, actionable, and encouraging. When discussing goals, mention specific goal names, remaining amounts, and provide concrete savings strategies.";
String fullPrompt = "User's expense data: " + (expenseContext != null ? expenseContext : "No expense data available") + 
                    "\n\nUser's financial goals: " + (goalsContext != null ? goalsContext : "No goals data available") +
                    "\n\nUser question: " + userMessage + 
                    "\n\nProvide helpful, specific advice based on their spending patterns and goals. If they ask about goals, reference the specific goals mentioned above.";

// Build JSON request
String jsonRequest = "{"
    + "\"model\": \"gpt-3.5-turbo\","
    + "\"messages\": ["
    + "{\"role\": \"system\", \"content\": \"" + escapeJson(systemPrompt) + "\"},"
    + "{\"role\": \"user\", \"content\": \"" + escapeJson(fullPrompt) + "\"}"
    + "],"
    + "\"max_tokens\": 500,"
    + "\"temperature\": 0.7"
    + "}";

try {
    URL url = new URL(apiUrl);
    HttpURLConnection conn = (HttpURLConnection) url.openConnection();
    conn.setRequestMethod("POST");
    conn.setRequestProperty("Content-Type", "application/json");
    conn.setRequestProperty("Authorization", "Bearer " + apiKey);
    conn.setDoOutput(true);
    
    // Send request
    OutputStreamWriter writer = new OutputStreamWriter(conn.getOutputStream());
    writer.write(jsonRequest);
    writer.flush();
    writer.close();
    
    // Read response
    int responseCode = conn.getResponseCode();
    if(responseCode == HttpURLConnection.HTTP_OK) {
        BufferedReader reader = new BufferedReader(new InputStreamReader(conn.getInputStream()));
        StringBuilder responseBody = new StringBuilder();
        String line;
        while((line = reader.readLine()) != null) {
            responseBody.append(line);
        }
        reader.close();
        
        // Parse JSON response using Gson
        String responseStr = responseBody.toString();
        String aiResponse = parseOpenAIResponse(responseStr);
        
        if(aiResponse != null && !aiResponse.isEmpty()) {
            out.print(aiResponse);
        } else {
            out.print("I'm having trouble processing that. Could you rephrase your question?");
        }
    } else {
        // Read error response
        BufferedReader errorReader = new BufferedReader(new InputStreamReader(conn.getErrorStream()));
        StringBuilder errorResponseBody = new StringBuilder();
        String errorLine;
        while((errorLine = errorReader.readLine()) != null) {
            errorResponseBody.append(errorLine);
        }
        errorReader.close();
        
        out.print("Sorry, I'm having technical difficulties. Please try again later.");
        System.err.println("OpenAI API Error: " + responseCode + " - " + errorResponseBody.toString());
    }
    
    conn.disconnect();
    
} catch(Exception e) {
    out.print("Sorry, I encountered an error. Please try again.");
    System.err.println("Error calling OpenAI API: " + e.getMessage());
    e.printStackTrace();
}
%>
