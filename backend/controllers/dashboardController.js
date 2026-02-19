const Detection = require("../models/Detection");
const Alert = require("../models/Alert");
const InImage = require("../models/InImage");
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
// Helper to generate search filter
const getSearchFilter = (search) => {
  if (!search) return {};
  const searchRegex = new RegExp(search, "i");
  return {
    $or: [
      { brand: searchRegex },
      { model_or_series: searchRegex },
      { product_type: searchRegex },
    ],
  };
};

// ... existing getDateFilters helper ...

// @desc    Get dashboard stats
// @route   GET /api/dashboard/stats
// @access  Private
const getStats = async (req, res) => {
  try {
    const { current, previous } = getDateFilters(req.query.range);
    const searchFilter = getSearchFilter(req.query.search);

    // Merge filters
    const filter = { ...current, ...searchFilter };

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
          },
        },
      ]);
      return (
        stats[0] || {
          totalItems: 0,
          highConfidence: 0,
          errorItems: 0,
        }
      );
    };

    const currentStats = await calculateStats(filter);
    let comparison = "0";

    if (previous) {
      // For comparison, we usually keep the SAME search filter but change the date
      const prevFilter = { ...previous, ...searchFilter };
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
        metals: 0, // Placeholder since yield_data is removed
        semiconductors: 0,
        battery: 0,
        structure: 0,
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
    const searchFilter = getSearchFilter(req.query.search);
    const filter = { ...searchFilter };

    // Optional type filter
    if (req.query.type && req.query.type !== "All") {
      filter.product_type = req.query.type;
    }

    // Optional confidence filter
    if (req.query.minConfidence) {
      filter.confidence = { $gte: parseInt(req.query.minConfidence) };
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
      metals: Object.fromEntries(doc.metals),
      semiconductors: Object.fromEntries(doc.semiconductors),
      battery: Object.fromEntries(doc.battery_materials),
      confidence: doc.confidence,
      createdAt: doc.createdAt,
      createdAtIST: doc.createdAtIST,
      timezone: doc.timezone,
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
    const searchFilter = getSearchFilter(req.query.search);
    const filter = { ...current, ...searchFilter };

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
    const searchFilter = getSearchFilter(req.query.search);
    const matchStage = { ...current, ...searchFilter };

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
    const searchFilter = getSearchFilter(req.query.search);
    const filter = { ...current, ...searchFilter };

    const unknown = await Detection.countDocuments({
      ...filter,
      product_type: "Unknown",
    });
    const lowConfidence = await Detection.countDocuments({
      ...filter,
      confidence: { $lt: 50 },
    });

    // Fetch alerts from the new Alert model (dataConnection)
    const alertCount = await Alert.countDocuments(filter);
    const recentAlerts = await Alert.find(filter)
      .sort({ timestamp: -1 })
      .limit(5);

    res.json({
      unknown,
      lowConfidence,
      repeatedScan: alertCount, // Mapping alertCount to repeatedScan for now to maintain UI compatibility, or we could add a new field
      recentAlerts: recentAlerts.map((a) => a.message),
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
    const searchFilter = getSearchFilter(req.query.search);
    const filter = { ...searchFilter };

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
    image,
    confidence,
    createdAtIST,
    timezone,
  } = req.body;

  try {
    const detection = await Detection.create({
      user: req.user ? req.user._id : null,
      product_type,
      brand,
      model_or_series,
      metals,
      semiconductors,
      battery_materials,
      image,
      confidence,
      createdAtIST,
      timezone,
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
