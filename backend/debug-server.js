const express = require("express");
const cors = require("cors");
const mongoose = require("mongoose");
require("dotenv").config();

const app = express();

app.use(cors());
app.use(express.json());

// Simple test route
app.get("/", (req, res) => {
  res.json({ message: "Server is running!", mongoStatus: mongoose.connection.readyState });
});

const PORT = process.env.PORT || 5000;
const MONGODB_URI = process.env.MONGODB_URI;

console.log("=".repeat(50));
console.log("🚀 EcoCare Backend Startup");
console.log("=".repeat(50));
console.log("Port:", PORT);
console.log("MongoDB URI:", MONGODB_URI?.substring(0, 50) + "...");
console.log("=".repeat(50));

// Connect to MongoDB
mongoose.connect(MONGODB_URI, {
  useNewUrlParser: true,
  useUnifiedTopology: true,
  socketTimeoutMS: 45000,
  serverSelectionTimeoutMS: 10000
})
.then(() => {
  console.log("✅ Connected to MongoDB");
  
  // Start server
  app.listen(PORT, () => {
    console.log(`✅ Server running on port ${PORT}`);
    console.log("Ready to accept requests...\n");
  });
})
.catch((err) => {
  console.error("❌ MongoDB Connection Error:");
  console.error(err.message);
  process.exit(1);
});
