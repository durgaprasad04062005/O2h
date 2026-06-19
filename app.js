// app.js - Main application entry point
// A simple Express.js web server for the o2h DevOps Assessment

const express = require('express');
const app = express();

// Define the port — use environment variable if available, fallback to 3000
const PORT = process.env.PORT || 3000;

// Route: GET /
// Returns a plain text greeting message
app.get('/', (req, res) => {
  res.send('Hello from o2h DevOps Assessment');
});

// Route: GET /health
// Health check endpoint — useful for CI/CD pipeline and container orchestration
app.get('/health', (req, res) => {
  res.status(200).json({ status: 'ok', message: 'Application is healthy' });
});

// Start the server and listen on the defined port
app.listen(PORT, () => {
  console.log(`Server is running on http://localhost:${PORT}`);
});

module.exports = app; // Export for testing purposes
