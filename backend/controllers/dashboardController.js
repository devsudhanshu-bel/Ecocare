const Detection = require("../models/Detection");
const { calculateYield } = require("../utils/materialCalculator");

// Helper to get date filter and previous period filter based on range param
const getDateFilters = (range) => {
  const now = new Date();
  let startDate, prevStartDate, prevEndDate;

  switch (range) {
    case "today":
      startDate = new Date(now.getFullYear(), now.getMonth(), now.getDate());
      prevStartDate = new Date(startDate);
      prevStartDate.setDate(prevStartDate.getDate() - 1);
      prevEndDate = new Date(startDate);
      break;
    case "week":
      const day = now.getDay() || 7;
      startDate = new Date(
        now.getFullYear(),
        now.getMonth(),
        now.getDate() - day + 1,
      );
      prevStartDate = new Date(startDate);
      prevStartDate.setDate(prevStartDate.getDate() - 7);
      prevEndDate = new Date(startDate);
      break;
    case "month":
      startDate = new Date(now.getFullYear(), now.getMonth(), 1);
      prevStartDate = new Date(now.getFullYear(), now.getMonth() - 1, 1);
      prevEndDate = new Date(startDate);
      break;
    case "year":
      startDate = new Date(now.getFullYear(), 0, 1);
      prevStartDate = new Date(now.getFullYear() - 1, 0, 1);
      prevEndDate = new Date(startDate);
      break;
    case "lifetime":
    default:
      return { current: {}, previous: null };
  }

  return {
    current: { createdAt: { $gte: startDate } },
    previous: { createdAt: { $gte: prevStartDate, $lt: prevEndDate } },
  };
};

// @desc    Get dashboard stats
// @route   GET /api/dashboard/stats
// @access  Private
const getStats = async (req, res) => {
  try {
    const { current, previous } = getDateFilters(req.query.range);
    const filter = { user: req.user._id, ...current };

    const calculateStats = async (queryFilter) => {
      const stats = await Detection.aggregate([
        { $match: queryFilter },
        {
          $group: {
            _id: null,
            totalItems: { $sum: 1 },
            highConfidence: {
              $sum: { $cond: [{ $gte: ["$confidence", 80] }, 1, 0] },
            },
            errorItems: {
              $sum: { $cond: [{ $lt: ["$confidence", 50] }, 1, 0] },
            },
            totalMetals: { $sum: "$yield_data.metals" },
            totalSemiconductors: { $sum: "$yield_data.semiconductors" },
            totalBattery: { $sum: "$yield_data.battery" },
            totalStructure: { $sum: "$yield_data.structure" },
          },
        },
      ]);
      return (
        stats[0] || {
          totalItems: 0,
          highConfidence: 0,
          errorItems: 0,
          totalMetals: 0,
          totalSemiconductors: 0,
          totalBattery: 0,
          totalStructure: 0,
        }
      );
    };

    const currentStats = await calculateStats(filter);
    let comparison = "0";

    if (previous) {
      const prevFilter = { user: req.user._id, ...previous };
      const prevStats = await calculateStats(prevFilter);
      if (prevStats.totalItems > 0) {
        const diff =
          ((currentStats.totalItems - prevStats.totalItems) /
            prevStats.totalItems) *
          100;
        comparison = (diff >= 0 ? "+" : "") + Math.round(diff);
      } else if (currentStats.totalItems > 0) {
        comparison = "+100";
      }
    }

    const detectionRate =
      currentStats.totalItems > 0
        ? Math.round(
            (currentStats.highConfidence / currentStats.totalItems) * 100,
          ) + "%"
        : "0%";

    res.json({
      totalItems: currentStats.totalItems,
      highConfidence: currentStats.highConfidence,
      errorItems: currentStats.errorItems,
      detectionRate,
      comparison,
      materialYield: {
        metals: Math.round(currentStats.totalMetals),
        semiconductors: Math.round(currentStats.totalSemiconductors),
        battery: Math.round(currentStats.totalBattery),
        structure: Math.round(currentStats.totalStructure),
      },
    });
  } catch (error) {
    res.status(500).json({ message: "Failed to fetch stats" });
  }
};

// @desc    Get detection history
// @route   GET /api/dashboard/history
// @access  Private
const getHistory = async (req, res) => {
  try {
    const filter = { user: req.user._id };

    // Optional type filter
    if (req.query.type && req.query.type !== "All") {
      filter.product_type = req.query.type;
    }

    // Optional confidence filter
    if (req.query.minConfidence) {
      filter.confidence = { $gte: parseInt(req.query.minConfidence) };
    }

    // Optional search filter
    if (req.query.search) {
      const searchRegex = new RegExp(req.query.search, "i");
      filter.$or = [
        { brand: searchRegex },
        { model_or_series: searchRegex },
        { product_type: searchRegex },
      ];
    }

    // Pagination
    const page = parseInt(req.query.page) || 1;
    const limit = parseInt(req.query.limit) || 20;
    const skip = (page - 1) * limit;

    const totalCount = await Detection.countDocuments(filter);
    const detections = await Detection.find(filter)
      .sort({ createdAt: -1 })
      .skip(skip)
      .limit(limit);

    // Map field names to match Flutter expectations
    const mappedDetections = detections.map((doc) => ({
      _id: doc._id,
      brand: doc.brand,
      model: doc.model_or_series,
      category: doc.product_type,
      image: doc.image,
      specs: {},
      metals: doc.metals,
      semiconductors: doc.semiconductors,
      battery: doc.battery_materials,
      structure: doc.structural_materials,
      confidence: doc.confidence,
      createdAt: doc.createdAt,
    }));

    res.json({
      data: mappedDetections,
      pagination: {
        totalCount,
        currentPage: page,
        totalPages: Math.ceil(totalCount / limit),
      },
    });
  } catch (error) {
    res.status(500).json({ message: "Failed to fetch history" });
  }
};

// @desc    Get recent detections
// @route   GET /api/dashboard/recent
// @access  Private
const getRecent = async (req, res) => {
  try {
    const { current } = getDateFilters(req.query.range);
    const filter = { user: req.user._id, ...current };

    const detections = await Detection.find(filter)
      .sort({ createdAt: -1 })
      .limit(10)
      .select("brand model_or_series product_type createdAt");

    const mapped = detections.map((doc) => ({
      source: `${doc.brand} ${doc.model_or_series}`,
      category: doc.product_type,
      date: doc.createdAt,
    }));

    res.json(mapped);
  } catch (error) {
    res.status(500).json({ message: "Failed to fetch recent detections" });
  }
};

// @desc    Get material/category counts for charts
// @route   GET /api/dashboard/materials
// @access  Private
const getMaterials = async (req, res) => {
  try {
    const { current } = getDateFilters(req.query.range);
    const matchStage = { user: req.user._id, ...current };

    const result = await Detection.aggregate([
      { $match: matchStage },
      { $group: { _id: "$product_type", count: { $sum: 1 } } },
      { $sort: { count: -1 } },
    ]);

    const materials = result.map((item) => ({
      label: item._id,
      count: item.count,
    }));

    res.json(materials);
  } catch (error) {
    res.status(500).json({ message: "Failed to fetch materials data" });
  }
};

// @desc    Get alerts data
// @route   GET /api/dashboard/alerts
// @access  Private
const getAlerts = async (req, res) => {
  try {
    const { current } = getDateFilters(req.query.range);
    const filter = { user: req.user._id, ...current };

    const unknown = await Detection.countDocuments({
      ...filter,
      product_type: "Unknown",
    });
    const lowConfidence = await Detection.countDocuments({
      ...filter,
      confidence: { $lt: 50 },
    });

    // Repeated scans: detections with same brand+model appearing more than once
    const repeatedResult = await Detection.aggregate([
      { $match: filter },
      {
        $group: {
          _id: { brand: "$brand", model: "$model_or_series" },
          count: { $sum: 1 },
        },
      },
      { $match: { count: { $gt: 1 } } },
      { $count: "total" },
    ]);
    const repeatedScan =
      repeatedResult.length > 0 ? repeatedResult[0].total : 0;

    res.json({
      unknown,
      lowConfidence,
      repeatedScan,
    });
  } catch (error) {
    res.status(500).json({ message: "Failed to fetch alerts" });
  }
};

// @desc    Get detection accuracy trend over time
// @route   GET /api/dashboard/accuracy
// @access  Private
const getAccuracy = async (req, res) => {
  try {
    const filter = { user: req.user._id };

    // Get detections grouped by day for the last 30 days
    const thirtyDaysAgo = new Date();
    thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30);
    filter.createdAt = { $gte: thirtyDaysAgo };

    const result = await Detection.aggregate([
      { $match: filter },
      {
        $group: {
          _id: { $dateToString: { format: "%Y-%m-%d", date: "$createdAt" } },
          avgConfidence: { $avg: "$confidence" },
          count: { $sum: 1 },
        },
      },
      { $sort: { _id: 1 } },
    ]);

    const trend = result.map((item) => ({
      date: item._id,
      confidence: Math.round(item.avgConfidence),
      count: item.count,
    }));

    res.json(trend);
  } catch (error) {
    res.status(500).json({ message: "Failed to fetch accuracy data" });
  }
};

// @desc    Add new detection
// @route   POST /api/dashboard/add
// @access  Private
const addDetection = async (req, res) => {
  const {
    product_type,
    brand,
    model_or_series,
    metals,
    semiconductors,
    battery_materials,
    structural_materials,
    image,
    confidence,
    weight,
  } = req.body;

  try {
    const totalWeight = weight || 200; // Default 200g if not specified
    const calculatedYield = calculateYield(product_type, totalWeight);

    const detection = await Detection.create({
      user: req.user._id,
      product_type,
      brand,
      model_or_series,
      metals,
      semiconductors,
      battery_materials,
      structural_materials,
      image,
      confidence,
      total_weight: totalWeight,
      yield_data: calculatedYield,
    });

    if (detection) {
      if (req.app.get("io")) {
        const io = req.app.get("io");
        io.emit("detection:new", {
          _id: detection._id,
          brand: detection.brand,
          model: detection.model_or_series,
          category: detection.product_type,
          confidence: detection.confidence,
          createdAt: detection.createdAt,
        });
      }

      res.status(201).json(detection);
    } else {
      res.status(400).json({ message: "Invalid detection data" });
    }
  } catch (error) {
    res.status(500).json({ message: "Failed to add detection" });
  }
};

module.exports = {
  getStats,
  getHistory,
  getRecent,
  getMaterials,
  getAlerts,
  getAccuracy,
  addDetection,
};
