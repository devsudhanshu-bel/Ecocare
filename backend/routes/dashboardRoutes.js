const express = require('express');
const router = express.Router();
const { getStats, getHistory, getRecent, getMaterials, getAlerts, getAccuracy, addDetection } = require('../controllers/dashboardController');
const { protect } = require('../middleware/authMiddleware');

router.get('/stats', protect, getStats);
router.get('/history', protect, getHistory);
router.get('/recent', protect, getRecent);
router.get('/materials', protect, getMaterials);
router.get('/alerts', protect, getAlerts);
router.get('/accuracy', protect, getAccuracy);
router.post('/add', protect, addDetection);

module.exports = router;
