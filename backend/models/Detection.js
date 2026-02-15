const mongoose = require("mongoose");

const detectionSchema = mongoose.Schema(
  {
    user: {
      type: mongoose.Schema.Types.ObjectId,
      required: true,
      ref: "User",
      index: true,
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
      type: [String],
      default: [],
    },
    semiconductors: {
      type: [String],
      default: [],
    },
    battery_materials: {
      type: [String],
      default: [],
    },
    structural_materials: {
      type: [String],
      default: [],
    },
    confidence: {
      type: Number,
      default: 100,
      min: 0,
      max: 100,
    },
    total_weight: {
      type: Number,
      default: 0,
    },
    yield_data: {
      metals: { type: Number, default: 0 },
      semiconductors: { type: Number, default: 0 },
      battery: { type: Number, default: 0 },
      structure: { type: Number, default: 0 },
    },
  },
  {
    timestamps: true,
  },
);

const Detection = mongoose.model("Detection", detectionSchema);
module.exports = Detection;
