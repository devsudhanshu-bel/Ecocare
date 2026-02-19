const mongoose = require("mongoose");
const { getDataConnection } = require("../config/db");

const inImageSchema = mongoose.Schema(
  {
    image_url: {
      type: String,
      required: true,
    },
    uploaded_at: {
      type: Date,
      default: Date.now,
    },
  },
  {
    collection: "images", // Specifying collection name as per user request structure
    timestamps: false,
  },
);

const InImage = getDataConnection().model("InImage", inImageSchema);
module.exports = InImage;
