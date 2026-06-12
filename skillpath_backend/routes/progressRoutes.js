const express = require('express');
const { getProgress, submitQuiz, getUserProgressList, enrollInCourse } = require('../controllers/progressController');
const { protect } = require('../middleware/authMiddleware');

const router = express.Router();

router.get('/', protect, getUserProgressList);
router.get('/:courseId', protect, getProgress);
router.post('/:courseId/enroll', protect, enrollInCourse);
router.post('/:courseId/modules/:moduleIndex/quiz', protect, submitQuiz);

module.exports = router;
