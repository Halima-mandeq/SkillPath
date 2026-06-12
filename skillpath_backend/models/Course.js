const mongoose = require('mongoose');

const ResourceSchema = new mongoose.Schema({
  name: {
    type: String,
    required: true
  },
  type: {
    type: String,
    enum: ['doc', 'video'],
    required: true
  },
  link: {
    type: String,
    required: true
  },
  description: {
    type: String
  },
  estimatedMinutes: {
    type: Number
  }
});

const QuizQuestionSchema = new mongoose.Schema({
  question: {
    type: String,
    required: true
  },
  options: {
    type: [String],
    required: true
  },
  correctOptionIndex: {
    type: Number,
    required: true
  }
});

const ModuleSchema = new mongoose.Schema({
  title: {
    type: String,
    required: true
  },
  order: {
    type: Number,
    required: true
  },
  resources: [ResourceSchema],
  quiz: [QuizQuestionSchema]
});

const CourseSchema = new mongoose.Schema({
  title: {
    type: String,
    required: [true, 'Please add a course title'],
    trim: true
  },
  categoryId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Category',
    required: true
  },
  difficultyTag: {
    type: String,
    enum: ['frontend', 'backend', 'fullstack'],
    required: true
  },
  modules: [ModuleSchema]
});

module.exports = mongoose.model('Course', CourseSchema);
