const User = require('../models/User');
const jwt = require('jsonwebtoken');
const Progress = require('../models/Progress');
const Course = require('../models/Course');
const Notification = require('../models/Notification');

// Helper to generate JWT
const generateToken = (id) => {
  return jwt.sign({ id }, process.env.JWT_SECRET || 'supersecretkey123_skillpath', {
    expiresIn: process.env.JWT_EXPIRE || '30d'
  });
};

// @desc    Register user
// @route   POST /api/auth/register
// @access  Public
exports.register = async (req, res) => {
  try {
    const { name, email, password, role } = req.body;

    // Check if user exists
    const userExists = await User.findOne({ email });
    if (userExists) {
      return res.status(400).json({ success: false, message: 'User already exists' });
    }

    // Create user (force status to active)
    const user = await User.create({
      name,
      email,
      password,
      role: role || 'student',
      status: 'active'
    });

    // Create welcome notification
    await Notification.create({
      userId: user._id,
      title: 'Welcome to SkillPath! 🌱',
      body: 'Embark on a customized learning journey designed to build real-world developer skills. Explore catalog to begin.',
      type: 'info'
    });

    const token = generateToken(user._id);

    res.status(201).json({
      success: true,
      token,
      user: {
        id: user._id,
        name: user.name,
        email: user.email,
        role: user.role,
        status: user.status
      }
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Login user
// @route   POST /api/auth/login
// @access  Public
exports.login = async (req, res) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({ success: false, message: 'Please provide email and password' });
    }

    // Check for user
    const user = await User.findOne({ email }).select('+password');
    if (!user) {
      return res.status(401).json({ success: false, message: 'Invalid credentials' });
    }

    // Check if blocked
    if (user.status === 'blocked') {
      return res.status(403).json({ success: false, message: 'Your account has been blocked' });
    }

    // Match password
    const isMatch = await user.matchPassword(password);
    if (!isMatch) {
      return res.status(401).json({ success: false, message: 'Invalid credentials' });
    }

    const token = generateToken(user._id);

    res.status(200).json({
      success: true,
      token,
      user: {
        id: user._id,
        name: user.name,
        email: user.email,
        role: user.role,
        status: user.status
      }
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Get current user details
// @route   GET /api/auth/me
// @access  Private
exports.getMe = async (req, res) => {
  try {
    const user = await User.findById(req.user.id);
    res.status(200).json({
      success: true,
      user: {
        id: user._id,
        name: user.name,
        email: user.email,
        role: user.role,
        status: user.status
      }
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Forgot Password (Mock reset link / verification)
// @route   POST /api/auth/forgotpassword
// @access  Public
exports.forgotPassword = async (req, res) => {
  try {
    const { email } = req.body;
    const user = await User.findOne({ email });
    if (!user) {
      return res.status(404).json({ success: false, message: 'No user with that email found' });
    }

    // Return success message with mock OTP and resetToken
    res.status(200).json({
      success: true,
      message: 'Password reset request received. Check your email or use the /resetpassword route.',
      otp: '123456',
      resetToken: `mock_token_${user._id}`
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Reset Password (Mock)
// @route   PUT /api/auth/resetpassword/:resetToken
// @access  Public
exports.resetPassword = async (req, res) => {
  try {
    const { resetToken } = req.params;
    const { password } = req.body;

    if (!resetToken.startsWith('mock_token_')) {
      return res.status(400).json({ success: false, message: 'Invalid reset token' });
    }

    const userId = resetToken.split('mock_token_')[1];
    const user = await User.findById(userId);
    if (!user) {
      return res.status(404).json({ success: false, message: 'User not found' });
    }

    // Update password
    user.password = password;
    await user.save();

    res.status(200).json({
      success: true,
      message: 'Password reset successful'
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Get all users (Admin only)
// @route   GET /api/auth/users
// @access  Private/Admin
exports.getUsers = async (req, res) => {
  try {
    const users = await User.find({}).select('-password');
    res.status(200).json({ success: true, users });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Block or Unblock user (Admin only)
// @route   PUT /api/auth/users/:id/status
// @access  Private/Admin
exports.updateUserStatus = async (req, res) => {
  try {
    const { status } = req.body; // 'active' or 'blocked'
    if (!['active', 'blocked'].includes(status)) {
      return res.status(400).json({ success: false, message: 'Invalid status value' });
    }

    const user = await User.findById(req.params.id);
    if (!user) {
      return res.status(404).json({ success: false, message: 'User not found' });
    }

    if (user.role === 'admin') {
      return res.status(400).json({ success: false, message: 'Cannot change status of admin user' });
    }

    user.status = status;
    await user.save();

    res.status(200).json({
      success: true,
      message: `User has been successfully ${status}`,
      user: {
        id: user._id,
        name: user.name,
        email: user.email,
        role: user.role,
        status: user.status
      }
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};

// @desc    Get Admin Stats
// @route   GET /api/auth/admin/stats
// @access  Private/Admin
exports.getAdminStats = async (req, res) => {
  try {
    const totalUsers = await User.countDocuments({ role: 'student' });
    const allUsers = await User.find({ role: 'student' }).select('-password');
    const courses = await Course.find({});
    const activeCourses = courses.length;

    let totalModules = 0;
    courses.forEach(c => {
      totalModules += c.modules.length;
    });

    const progressRecords = await Progress.find({});
    let quizzesTaken = 0;
    let totalScoreSum = 0;
    let quizScoreCount = 0;

    let totalCompleted = 0;
    let totalExpectedModules = 0;

    progressRecords.forEach(prog => {
      // Find course
      const course = courses.find(c => c._id.toString() === prog.courseId.toString());
      if (course) {
        totalExpectedModules += course.modules.length;
        totalCompleted += prog.completedModules.length;
      }

      if (prog.quizScores) {
        prog.quizScores.forEach((score) => {
          quizzesTaken++;
          totalScoreSum += score;
          quizScoreCount++;
        });
      }
    });

    const passRate = quizScoreCount > 0 ? Math.round(totalScoreSum / quizScoreCount) : 0;
    const completionRate = totalExpectedModules > 0 ? Math.round((totalCompleted / totalExpectedModules) * 100) : 0;

    // Calculate monthly registration trends for the last 6 months
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    const trendMap = {};
    const now = new Date();
    for (let i = 5; i >= 0; i--) {
      const d = new Date(now.getFullYear(), now.getMonth() - i, 1);
      const label = `${months[d.getMonth()]} ${d.getFullYear().toString().substr(-2)}`;
      trendMap[label] = 0;
    }
    allUsers.forEach(u => {
      const uDate = new Date(u.createdAt || Date.now());
      const label = `${months[uDate.getMonth()]} ${uDate.getFullYear().toString().substr(-2)}`;
      if (trendMap[label] !== undefined) {
        trendMap[label]++;
      }
    });
    const registrationTrend = Object.keys(trendMap).map(key => ({
      label: key,
      count: trendMap[key]
    }));

    // Calculate enrollments per course
    const courseEnrollments = courses.map(c => {
      const count = progressRecords.filter(p => p.courseId.toString() === c._id.toString()).length;
      return {
        courseTitle: c.title,
        count
      };
    });

    res.status(200).json({
      success: true,
      stats: {
        totalUsers,
        activeCourses,
        totalModules,
        quizzesTaken,
        passRate,
        completionRate,
        registrationTrend,
        courseEnrollments
      },
      userList: allUsers.map(user => {
        // Find progress for this user
        const userProgress = progressRecords.filter(p => p.userId.toString() === user._id.toString());
        let totalModulesForEnrolled = 0;
        let completedModulesForEnrolled = 0;

        userProgress.forEach(up => {
          const c = courses.find(course => course._id.toString() === up.courseId.toString());
          if (c) {
            totalModulesForEnrolled += c.modules.length;
            completedModulesForEnrolled += up.completedModules.length;
          }
        });

        const progressPct = totalModulesForEnrolled > 0 
          ? Math.round((completedModulesForEnrolled / totalModulesForEnrolled) * 100)
          : 0;

        return {
          id: user._id,
          name: user.name,
          email: user.email,
          role: user.role,
          status: user.status,
          progress: `${progressPct}%`
        };
      })
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
};
