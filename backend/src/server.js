const express = require("express");
const cors = require("cors");
const dotenv = require("dotenv");

const connectDB = require("./config/db");

dotenv.config();

const app = express();

// Security Hardening: Disable Express fingerprint header
app.disable("x-powered-by");

// Security Hardening: Body parsers with strict size limits
app.use(express.json({ limit: "10kb" }));
app.use(express.urlencoded({ extended: true, limit: "10kb" }));

// Enable CORS
app.use(cors());

// Connect Database
connectDB();

// Root Health Check Route
app.get("/", (req, res) => {
  res.status(200).json({ status: "online", message: "Vyapari Backend is running" });
});

// Routes
const reminderRoutes = require("./routes/reminderRoutes");
app.use("/api/reminders", reminderRoutes);

// 404 Handler
app.use((req, res) => {
  res.status(404).json({ message: "Route not found" });
});

// Centralized Error Handler (prevents leaking internal stack traces)
app.use((err, req, res, next) => {
  console.error("Unhandled error:", err);
  res.status(err.status || 500).json({
    message: err.message || "An unexpected error occurred",
  });
});

const PORT = process.env.PORT || 5000;

app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});

