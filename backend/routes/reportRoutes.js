const express = require("express");
const router = express.Router();
const { downloadCSV } = require("../controllers/reportController");
const { protect } = require("../middleware/authMiddleware");

router.get("/csv", protect, downloadCSV);

module.exports = router;
