const express = require('express');
const { getUserNotifications, markAllRead } = require('../controllers/notificationController');
const { protect } = require('../middleware/authMiddleware');

const router = express.Router();

router.get('/', protect, getUserNotifications);
router.put('/mark-read', protect, markAllRead);

module.exports = router;
