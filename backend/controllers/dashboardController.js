const Detection = require('../models/Detection');

// Helper to get date filter based on range param
const getDateFilter = (range) => {
    const now = new Date();
    let startDate;
    switch (range) {
        case 'today':
            startDate = new Date(now.getFullYear(), now.getMonth(), now.getDate());
            break;
        case 'month':
            startDate = new Date(now.getFullYear(), now.getMonth(), 1);
            break;
        case 'year':
            startDate = new Date(now.getFullYear(), 0, 1);
            break;
        case 'lifetime':
        default:
            return {};
    }
    return { createdAt: { $gte: startDate } };
};

// @desc    Get dashboard stats
// @route   GET /api/dashboard/stats
// @access  Private
const getStats = async (req, res) => {
    try {
        const dateFilter = getDateFilter(req.query.range);
        const userFilter = { user: req.user._id };
        const filter = { ...userFilter, ...dateFilter };

        const totalItems = await Detection.countDocuments(filter);

        // Calculate detection rate based on high-confidence detections
        const highConfidence = await Detection.countDocuments({ ...filter, confidence: { $gte: 80 } });
        const detectionRate = totalItems > 0 ? Math.round((highConfidence / totalItems) * 100) + '%' : '0%';

        // Error items = low confidence or unknown detections
        const errorItems = await Detection.countDocuments({ ...filter, confidence: { $lt: 50 } });

        res.json({
            totalItems,
            detectionRate,
            errorItems
        });
    } catch (error) {
        res.status(500).json({ message: 'Failed to fetch stats' });
    }
};

// @desc    Get detection history
// @route   GET /api/dashboard/history
// @access  Private
const getHistory = async (req, res) => {
    try {
        const filter = { user: req.user._id };

        // Optional type filter
        if (req.query.type && req.query.type !== 'All') {
            filter.product_type = req.query.type;
        }

        // Optional search filter
        if (req.query.search) {
            const searchRegex = new RegExp(req.query.search, 'i');
            filter.$or = [
                { brand: searchRegex },
                { model_or_series: searchRegex },
                { product_type: searchRegex }
            ];
        }

        const detections = await Detection.find(filter).sort({ createdAt: -1 });

        // Map field names to match Flutter expectations
        const mappedDetections = detections.map(doc => ({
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
            createdAt: doc.createdAt
        }));

        res.json(mappedDetections);
    } catch (error) {
        res.status(500).json({ message: 'Failed to fetch history' });
    }
};

// @desc    Get recent detections
// @route   GET /api/dashboard/recent
// @access  Private
const getRecent = async (req, res) => {
    try {
        const dateFilter = getDateFilter(req.query.range);
        const filter = { user: req.user._id, ...dateFilter };

        const detections = await Detection.find(filter)
            .sort({ createdAt: -1 })
            .limit(10)
            .select('brand model_or_series product_type createdAt');

        const mapped = detections.map(doc => ({
            source: `${doc.brand} ${doc.model_or_series}`,
            category: doc.product_type,
            date: doc.createdAt
        }));

        res.json(mapped);
    } catch (error) {
        res.status(500).json({ message: 'Failed to fetch recent detections' });
    }
};

// @desc    Get material/category counts for charts
// @route   GET /api/dashboard/materials
// @access  Private
const getMaterials = async (req, res) => {
    try {
        const dateFilter = getDateFilter(req.query.range);
        const matchStage = { user: req.user._id };
        if (dateFilter.createdAt) {
            matchStage.createdAt = dateFilter.createdAt;
        }

        const result = await Detection.aggregate([
            { $match: matchStage },
            { $group: { _id: '$product_type', count: { $sum: 1 } } },
            { $sort: { count: -1 } }
        ]);

        const materials = result.map(item => ({
            label: item._id,
            count: item.count
        }));

        res.json(materials);
    } catch (error) {
        res.status(500).json({ message: 'Failed to fetch materials data' });
    }
};

// @desc    Get alerts data
// @route   GET /api/dashboard/alerts
// @access  Private
const getAlerts = async (req, res) => {
    try {
        const dateFilter = getDateFilter(req.query.range);
        const filter = { user: req.user._id, ...dateFilter };

        const unknown = await Detection.countDocuments({ ...filter, product_type: 'Unknown' });
        const lowConfidence = await Detection.countDocuments({ ...filter, confidence: { $lt: 50 } });

        // Repeated scans: detections with same brand+model appearing more than once
        const repeatedResult = await Detection.aggregate([
            { $match: filter },
            { $group: { _id: { brand: '$brand', model: '$model_or_series' }, count: { $sum: 1 } } },
            { $match: { count: { $gt: 1 } } },
            { $count: 'total' }
        ]);
        const repeatedScan = repeatedResult.length > 0 ? repeatedResult[0].total : 0;

        res.json({
            unknown,
            lowConfidence,
            repeatedScan
        });
    } catch (error) {
        res.status(500).json({ message: 'Failed to fetch alerts' });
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
                    _id: { $dateToString: { format: '%Y-%m-%d', date: '$createdAt' } },
                    avgConfidence: { $avg: '$confidence' },
                    count: { $sum: 1 }
                }
            },
            { $sort: { _id: 1 } }
        ]);

        const trend = result.map(item => ({
            date: item._id,
            confidence: Math.round(item.avgConfidence),
            count: item.count
        }));

        res.json(trend);
    } catch (error) {
        res.status(500).json({ message: 'Failed to fetch accuracy data' });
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
        confidence
    } = req.body;

    try {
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
            confidence
        });

        if (detection) {
            if (req.app.get('io')) {
                const io = req.app.get('io');
                io.emit('detection:new', {
                    _id: detection._id,
                    brand: detection.brand,
                    model: detection.model_or_series,
                    category: detection.product_type,
                    confidence: detection.confidence,
                    createdAt: detection.createdAt
                });
            }

            res.status(201).json(detection);
        } else {
            res.status(400).json({ message: 'Invalid detection data' });
        }
    } catch (error) {
        res.status(500).json({ message: 'Failed to add detection' });
    }
};

module.exports = {
    getStats,
    getHistory,
    getRecent,
    getMaterials,
    getAlerts,
    getAccuracy,
    addDetection
};
