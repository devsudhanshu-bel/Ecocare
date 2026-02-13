const express = require("express");
const router = express.Router();

const { registerUser, loginUser } = require("../controllers/authController");

const { validateRegister } = require("../middleware/validationMiddleware");

router.post("/signup", validateRegister, registerUser);
router.post("/login", loginUser);

// Issue 1: Add /register alias
router.post("/register", registerUser);

module.exports = router;
