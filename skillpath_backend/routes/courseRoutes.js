const express = require('express');
const {
  getCategories,
  createCategory,
  getCourses,
  getCourseById,
  createCourse,
  updateCourse,
  deleteCourse,
  redirectToModuleVideo
} = require('../controllers/courseController');
const { protect, authorize } = require('../middleware/authMiddleware');

const router = express.Router();

// Categories routes
router.get('/categories', getCategories);
router.post('/categories', protect, authorize('admin'), createCategory);

// Courses routes
router.get('/', getCourses);
router.get('/:id', getCourseById);
router.post('/', protect, authorize('admin'), createCourse);
router.put('/:id', protect, authorize('admin'), updateCourse);
router.delete('/:id', protect, authorize('admin'), deleteCourse);

// Special Video deep link route
router.get('/:courseId/modules/:moduleIndex/video', protect, redirectToModuleVideo);

module.exports = router;
