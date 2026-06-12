const Progress = require('../models/Progress');
const Course = require('../models/Course');
const Notification = require('../models/Notification');

// @desc    Get user's progress for a course
// @route   GET /api/progress/:courseId
// @access  Private
exports.getProgress = async (req, res) => {
  try {
    const { courseId } = req.params;
    const userId = req.user.id;

    // Check if course exists
    const course = await Course.findById(courseId);
    if (!course) {
      return res.status(404).json({ success: false, message: 'Course not found' });
    }

    // Find progress (do not auto-create, return null if not enrolled)
    const progress = await Progress.findOne({ userId, courseId });

    res.status(200).json({ success: true, progress });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Get all progress records of logged-in user
// @route   GET /api/progress
// @access  Private
exports.getUserProgressList = async (req, res) => {
  try {
    const userId = req.user.id;
    const progressList = await Progress.find({ userId });
    res.status(200).json({ success: true, progress: progressList });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Enroll in a course
// @route   POST /api/progress/:courseId/enroll
// @access  Private
exports.enrollInCourse = async (req, res) => {
  try {
    const { courseId } = req.params;
    const userId = req.user.id;

    // Check if course exists
    const course = await Course.findById(courseId);
    if (!course) {
      return res.status(404).json({ success: false, message: 'Course not found' });
    }

    let progress = await Progress.findOne({ userId, courseId });
    if (!progress) {
      progress = await Progress.create({
        userId,
        courseId,
        completedModules: [],
        unlockedModules: [0], // First module unlocked by default
        quizScores: {}
      });
    }

    res.status(201).json({ success: true, progress });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Submit module quiz and update progress
// @route   POST /api/progress/:courseId/modules/:moduleIndex/quiz
// @access  Private
exports.submitQuiz = async (req, res) => {
  try {
    const { courseId, moduleIndex } = req.params;
    const { answers } = req.body; // Array of selected option indices: [0, 1, 2]
    const userId = req.user.id;
    const mIdx = parseInt(moduleIndex, 10);

    const course = await Course.findById(courseId);
    if (!course) {
      return res.status(404).json({ success: false, message: 'Course not found' });
    }

    const moduleItem = course.modules[mIdx];
    if (!moduleItem) {
      return res.status(404).json({ success: false, message: 'Module not found' });
    }

    const quizQuestions = moduleItem.quiz;
    if (!quizQuestions || quizQuestions.length === 0) {
      return res.status(400).json({ success: false, message: 'No quiz available for this module' });
    }

    if (!answers || !Array.isArray(answers) || answers.length !== quizQuestions.length) {
      return res.status(400).json({
        success: false,
        message: `Please provide answers for all ${quizQuestions.length} questions`
      });
    }

    // Calculate score
    let correctCount = 0;
    quizQuestions.forEach((q, idx) => {
      if (answers[idx] === q.correctOptionIndex) {
        correctCount++;
      }
    });

    const scorePercentage = Math.round((correctCount / quizQuestions.length) * 100);
    const passed = scorePercentage >= 70; // 70% threshold

    // Find or create progress
    let progress = await Progress.findOne({ userId, courseId });
    if (!progress) {
      progress = new Progress({
        userId,
        courseId,
        completedModules: [],
        unlockedModules: [0],
        quizScores: {}
      });
    }

    // Verify module is actually unlocked before scoring it
    if (!progress.unlockedModules.includes(mIdx)) {
      return res.status(403).json({ success: false, message: 'This module is locked' });
    }

    // Save score in map (mongoose requires Map methods or marking modified)
    progress.quizScores.set(mIdx.toString(), scorePercentage);

    if (passed) {
      // Mark as completed if not already
      if (!progress.completedModules.includes(mIdx)) {
        progress.completedModules.push(mIdx);
      }

      // Unlock next module if it exists
      const nextModuleIdx = mIdx + 1;
      if (nextModuleIdx < course.modules.length) {
        if (!progress.unlockedModules.includes(nextModuleIdx)) {
          progress.unlockedModules.push(nextModuleIdx);
        }
      }

      // Create passed notification
      try {
        await Notification.create({
          userId,
          title: 'Quiz Passed Successfully! ✓',
          body: `You scored ${scorePercentage}% on the "${moduleItem.title}" Quiz.`,
          type: 'success'
        });

        // Check if course is completed
        if (progress.completedModules.length === course.modules.length) {
          await Notification.create({
            userId,
            title: 'Certificate Unlocked! 🎓',
            body: `Congratulations! You completed "${course.title}" and passed all module quizzes. Check your Certificates page.`,
            type: 'success'
          });
        }
      } catch (err) {
        console.error('Notification creation failed:', err);
      }
    }

    await progress.save();

    res.status(200).json({
      success: true,
      score: scorePercentage,
      passed,
      correctCount,
      totalQuestions: quizQuestions.length,
      progress
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};
