const Course = require('../models/Course');
const Category = require('../models/Category');
const User = require('../models/User');
const Notification = require('../models/Notification');

// @desc    Get all categories
// @route   GET /api/courses/categories
// @access  Public
exports.getCategories = async (req, res) => {
  try {
    const categories = await Category.find({});
    res.status(200).json({ success: true, categories });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Create a category
// @route   POST /api/courses/categories
// @access  Private/Admin
exports.createCategory = async (req, res) => {
  try {
    const { name, description } = req.body;
    const category = await Category.create({ name, description });
    res.status(201).json({ success: true, category });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Get all courses (optional filters)
// @route   GET /api/courses
// @access  Public
exports.getCourses = async (req, res) => {
  try {
    const query = {};
    if (req.query.categoryId) query.categoryId = req.query.categoryId;
    if (req.query.difficultyTag) query.difficultyTag = req.query.difficultyTag;

    const courses = await Course.find(query).populate('categoryId', 'name');
    res.status(200).json({ success: true, courses });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Get single course by ID
// @route   GET /api/courses/:id
// @access  Public
exports.getCourseById = async (req, res) => {
  try {
    const course = await Course.findById(req.params.id).populate('categoryId', 'name');
    if (!course) {
      return res.status(404).json({ success: false, message: 'Course not found' });
    }
    res.status(200).json({ success: true, course });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Create a course
// @route   POST /api/courses
// @access  Private/Admin
exports.createCourse = async (req, res) => {
  try {
    const { title, categoryId, difficultyTag, modules } = req.body;
    
    // Check if category exists
    const category = await Category.findById(categoryId);
    if (!category) {
      return res.status(400).json({ success: false, message: 'Invalid category ID' });
    }

    const course = await Course.create({
      title,
      categoryId,
      difficultyTag,
      modules: modules || []
    });

    // Notify all students
    try {
      const students = await User.find({ role: 'student' });
      for (const student of students) {
        await Notification.create({
          userId: student._id,
          title: 'New Course Available! 🚀',
          body: `A new course "${title}" has been added. Dive in and explore.`,
          type: 'info'
        });
      }
    } catch (notifError) {
      console.error('Failed to create notifications for new course:', notifError);
    }

    res.status(201).json({ success: true, course });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Update a course
// @route   PUT /api/courses/:id
// @access  Private/Admin
exports.updateCourse = async (req, res) => {
  try {
    const course = await Course.findByIdAndUpdate(req.params.id, req.body, {
      new: true,
      runValidators: true
    });

    if (!course) {
      return res.status(404).json({ success: false, message: 'Course not found' });
    }

    res.status(200).json({ success: true, course });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Delete a course
// @route   DELETE /api/courses/:id
// @access  Private/Admin
exports.deleteCourse = async (req, res) => {
  try {
    const course = await Course.findByIdAndDelete(req.params.id);
    if (!course) {
      return res.status(404).json({ success: false, message: 'Course not found' });
    }
    res.status(200).json({ success: true, message: 'Course deleted successfully' });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Redirect to specific YouTube video deep link for a module
// @route   GET /api/courses/:courseId/modules/:moduleIndex/video
// @access  Private (or Public, but we protect it in routes)
exports.redirectToModuleVideo = async (req, res) => {
  try {
    const { courseId, moduleIndex } = req.params;
    const course = await Course.findById(courseId);
    if (!course) {
      return res.status(404).json({ success: false, message: 'Course not found' });
    }

    const idx = parseInt(moduleIndex, 10);
    const moduleItem = course.modules.find(m => m.order === idx || course.modules.indexOf(m) === idx);
    if (!moduleItem) {
      return res.status(404).json({ success: false, message: 'Module not found' });
    }

    // Find the first video resource
    const videoResource = moduleItem.resources.find(r => r.type === 'video');
    if (!videoResource) {
      return res.status(404).json({ success: false, message: 'No video resource found for this module' });
    }

    // Redirect to the YouTube Deep Link
    res.redirect(videoResource.link);
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};
