const User = require("../models/User");

// @desc    Get user profile
// @route   GET /api/user/profile
// @access  Private
const getUserProfile = async (req, res) => {
  const user = await User.findById(req.user._id);

  if (user) {
    res.json({
      _id: user._id,
      name: user.name,
      email: user.email,
      image: user.image || "",
    });
  } else {
    res.status(404).json({ message: "User not found" });
  }
};

// @desc    Update user profile
// @route   PUT /api/user/profile
// @access  Private
const updateUserProfile = async (req, res) => {
  const user = await User.findById(req.user._id);

  if (user) {
    user.name = req.body.name || user.name;
    user.email = req.body.email || user.email;

    // Handle image update if file is uploaded (Cloudinary) or url provided
    if (req.file && req.file.path) {
      // Delete old image from Cloudinary if it exists
      if (user.image && user.image.includes("cloudinary")) {
        try {
          const publicId = user.image.split("/").pop().split(".")[0];
          const folder = "ecocare_profiles/";
          const fullPublicId = folder + publicId;
          const { cloudinary } = require("../utils/cloudinary");
          await cloudinary.uploader.destroy(fullPublicId);
        } catch (error) {
          console.error("Error deleting old image from Cloudinary:", error);
        }
      }
      user.image = req.file.path;
    } else if (req.body.image === "") {
      // Clear old image from Cloudinary if it exists
      if (user.image && user.image.includes("cloudinary")) {
        try {
          const publicId = user.image.split("/").pop().split(".")[0];
          const folder = "ecocare_profiles/";
          const fullPublicId = folder + publicId;
          const { cloudinary } = require("../utils/cloudinary");
          await cloudinary.uploader.destroy(fullPublicId);
        } catch (error) {
          console.error("Error deleting old image from Cloudinary:", error);
        }
      }
      user.image = ""; // Support clearing image
    } else if (req.body.image) {
      user.image = req.body.image;
    }

    if (req.body.password) {
      user.password = req.body.password;
    }

    const updatedUser = await user.save();

    res.json({
      _id: updatedUser._id,
      name: updatedUser.name,
      email: updatedUser.email,
      image: updatedUser.image,
    });
  } else {
    res.status(404).json({ message: "User not found" });
  }
};

module.exports = {
  getUserProfile,
  updateUserProfile,
};
