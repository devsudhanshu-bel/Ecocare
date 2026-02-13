const { body, validationResult } = require("express-validator");

const validateRegister = [
  body("name").notEmpty().withMessage("Name is required").trim(),
  body("email")
    .isEmail()
    .withMessage("Please include a valid email")
    .normalizeEmail(),
  body("password")
    .isLength({ min: 6 })
    .withMessage("Password must be at least 6 characters long"),
  (req, res, next) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }
    next();
  },
];

const validateDetection = [
  body("brand").notEmpty().withMessage("Brand is required").trim(),
  body("model_or_series").notEmpty().withMessage("Model is required").trim(),
  body("product_type").notEmpty().withMessage("Product type is required"),
  body("confidence")
    .isFloat({ min: 0, max: 100 })
    .withMessage("Confidence must be between 0 and 100"),
  body("metals").optional().isArray().withMessage("Metals must be an array"),
  body("semiconductors")
    .optional()
    .isArray()
    .withMessage("Semiconductors must be an array"),
  body("battery_materials")
    .optional()
    .isArray()
    .withMessage("Battery materials must be an array"),
  body("structural_materials")
    .optional()
    .isArray()
    .withMessage("Structural materials must be an array"),
  (req, res, next) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }
    next();
  },
];

module.exports = { validateRegister, validateDetection };
