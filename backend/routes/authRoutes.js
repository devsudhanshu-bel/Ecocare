const express = require("express");
const router = express.Router();

const {
  registerUser,
  loginUser,
  forgotPassword,
  verifyOtp,
  resetPassword,
} = require("../controllers/authController");

const { validateRegister } = require("../middleware/validationMiddleware");

router.post("/signup", validateRegister, registerUser);
router.post("/login", loginUser);

// Password Reset Routes
router.post("/forgot-password", forgotPassword);
router.post("/verify-otp", verifyOtp);
router.post("/reset-password", resetPassword);

// Issue 1: Add /register alias
router.post("/register", registerUser);

module.exports = router;
