const mongoose = require("mongoose");
const { getDataConnection } = require("../config/db");

const alertSchema = mongoose.Schema(
  {
    message: {
      type: String,
      required: true,
    },
    timestamp: {
      type: Date,
      default: Date.now,
    },
  },
  {
    timestamps: false, // Structure provided doesn't show standard timestamps
  },
);

const Alert = getDataConnection().model("Alert", alertSchema);
module.exports = Alert;
