const mongoose = require("mongoose");
const { getDataConnection } = require("../config/db");

const detectionSchema = mongoose.Schema(
  {
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User",
      index: true,
      // user is optional now since some pi uploads might not be linked to user immediately
    },
    product_type: {
      type: String,
      required: true,
      index: true,
    },
    brand: {
      type: String,
      required: true,
    },
    model_or_series: {
      type: String,
      required: true,
    },
    image: {
      type: String,
      default: "",
    },
    metals: {
      type: Map,
      of: String,
      default: {},
    },
    semiconductors: {
      type: Map,
      of: String,
      default: {},
    },
    battery_materials: {
      type: Map,
      of: String,
      default: {},
    },
    confidence: {
      type: Number,
      default: 100,
    },
    createdAtIST: String,
    timezone: String,
  },
  {
    timestamps: true,
  },
);

const Detection = getDataConnection().model("Detection", detectionSchema);
module.exports = Detection;
