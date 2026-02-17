const Detection = require("../models/Detection");

// @desc    Download detection report as CSV
// @route   GET /api/reports/csv
// @access  Private
const downloadCSV = async (req, res) => {
  try {
    const detections = await Detection.find({ user: req.user._id }).sort({
      createdAt: -1,
    });

    let csv =
      "Date,Category,Brand,Model,Confidence,Weight(g),Metals(g),Semiconductors(g),Battery(g),Structure(g)\n";

    detections.forEach((d) => {
      csv += `${d.createdAt.toISOString()},${d.product_type},${d.brand},${
        d.model_or_series
      },${d.confidence},${d.total_weight},${d.yield_data.metals.toFixed(
        2,
      )},${d.yield_data.semiconductors.toFixed(2)},${d.yield_data.battery.toFixed(
        2,
      )},${d.yield_data.structure.toFixed(2)}\n`;
    });

    res.setHeader("Content-Type", "text/csv");
    res.setHeader(
      "Content-Disposition",
      'attachment; filename="ecocare_report.csv"',
    );
    res.status(200).send(csv);
  } catch (error) {
    res.status(500).json({ message: "Failed to generate report" });
  }
};

module.exports = { downloadCSV };
