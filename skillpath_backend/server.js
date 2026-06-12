const express = require('express');
const cors = require('cors');
const dotenv = require('dotenv');
const connectDB = require('./config/db');
const User = require('./models/User');
const Category = require('./models/Category');
const Course = require('./models/Course');

// Load environment variables (enable overriding system variables)
dotenv.config({ override: true });

// Connect to MongoDB
connectDB();

const app = express();

// Middlewares
app.use(cors());
app.use(express.json());

// Routes
app.use('/api/auth', require('./routes/authRoutes'));
app.use('/api/courses', require('./routes/courseRoutes'));
app.use('/api/progress', require('./routes/progressRoutes'));
app.use('/api/notifications', require('./routes/notificationRoutes'));

// Root endpoint
app.get('/', (req, res) => {
  res.send('SkillPath API is running...');
});

// Seed function
const seedDatabase = async () => {
  try {
    // Check if users exist
    const userCount = await User.countDocuments();
    let seededAdmin;
    if (userCount === 0) {
      seededAdmin = await User.create({
        name: 'SkillPath Admin',
        email: 'admin@skillpath.com',
        password: 'AdminPass123!', // will be auto-hashed by model pre-save hook
        role: 'admin',
        status: 'active'
      });
      console.log('Seeded default Admin: admin@skillpath.com / AdminPass123!');
    }

    // Check if categories exist
    const categoryCount = await Category.countDocuments();
    let frontendCat, backendCat, fullstackCat;
    if (categoryCount === 0) {
      frontendCat = await Category.create({
        name: 'Frontend Development',
        description: 'Client-side technologies including Flutter, React, HTML/CSS/JS.'
      });
      backendCat = await Category.create({
        name: 'Backend Development',
        description: 'Server-side technologies including Node.js, Express, databases, and APIs.'
      });
      fullstackCat = await Category.create({
        name: 'Fullstack Development',
        description: 'End-to-end applications integrating frontend and backend development.'
      });
      console.log('Seeded default Categories.');
    } else {
      frontendCat = await Category.findOne({ name: 'Frontend Development' });
    }

    // Check if courses exist
    const courseCount = await Course.countDocuments();
    if (courseCount === 0 && frontendCat) {
      await Course.create({
        title: 'Introduction to Flutter',
        categoryId: frontendCat._id,
        difficultyTag: 'frontend',
        modules: [
          {
            title: 'Flutter Basics',
            order: 0,
            resources: [
              {
                name: 'Flutter Introduction Doc',
                type: 'doc',
                link: 'https://docs.flutter.dev/'
              },
              {
                name: 'Flutter Basics Video',
                type: 'video',
                link: 'https://www.youtube.com/watch?v=fq4N0hgOWzU'
              }
            ],
            quiz: [
              {
                question: 'What language is Flutter written in?',
                options: ['Java', 'Kotlin', 'Dart', 'Swift'],
                correctOptionIndex: 2
              },
              {
                question: 'Is Flutter a cross-platform app development framework?',
                options: ['No', 'Yes'],
                correctOptionIndex: 1
              }
            ]
          },
          {
            title: 'State Management with Provider',
            order: 1,
            resources: [
              {
                name: 'Provider Documentation',
                type: 'doc',
                link: 'https://pub.dev/packages/provider'
              },
              {
                name: 'Flutter State Management Video',
                type: 'video',
                link: 'https://www.youtube.com/watch?v=3tm-R7ymwhc'
              }
            ],
            quiz: [
              {
                question: 'Which provider class exposes a value and rebuilds descendants upon ChangeNotifier notifyListeners()?',
                options: ['Provider', 'ChangeNotifierProvider', 'Consumer', 'ListenableProvider'],
                correctOptionIndex: 1
              },
              {
                question: 'What is the purpose of Consumer widget?',
                options: [
                  'To cache instances',
                  'To build a widget subtree and rebuild only when the listened model changes',
                  'To delete model data'
                ],
                correctOptionIndex: 1
              }
            ]
          }
        ]
      });
      console.log('Seeded default Course: Introduction to Flutter.');
    }
  } catch (error) {
    console.error('Seeding error:', error.message);
  }
};

// Seeding trigger
seedDatabase();

const PORT = process.env.PORT || 5000;
app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});
