const mongoose = require('mongoose');

const ProgressSchema = new mongoose.Schema({
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  courseId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Course',
    required: true
  },
  completedModules: {
    type: [Number], // Indices of completed modules (e.g. [0, 1])
    default: [0] // Let's default to empty or first module? Standard: empty, and unlocked starts with [0].
  },
  unlockedModules: {
    type: [Number], // Indices of unlocked modules (e.g. [0])
    default: [0] // First module is unlocked by default
  },
  quizScores: {
    type: Map, // key: moduleIndex (as string, e.g., "0"), value: score percentage or points
    of: Number,
    default: {}
  }
});

// Compound index to ensure unique progress per user per course
ProgressSchema.index({ userId: 1, courseId: 1 }, { unique: true });

module.exports = mongoose.model('Progress', ProgressSchema);
