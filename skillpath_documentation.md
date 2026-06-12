# 📚 SkillPath — Full Project Documentation

> A full-stack digital learning platform built with **Flutter** (frontend) and **Node.js + MongoDB** (backend). Students can browse courses, enroll, watch video resources, and pass quizzes to unlock modules. Admins can manage users, categories, and courses via a rich admin panel.

---

## Table of Contents

1. [Project Overview](#1-project-overview)
2. [Architecture Diagram](#2-architecture-diagram)
3. [Backend Documentation](#3-backend-documentation)
   - [Tech Stack](#backend-tech-stack)
   - [Project Structure](#backend-structure)
   - [Environment Variables](#environment-variables)
   - [Database Models](#database-models)
   - [API Endpoints Reference](#api-endpoints-reference)
4. [Frontend Documentation](#4-frontend-documentation)
   - [Tech Stack](#frontend-tech-stack)
   - [Project Structure](#frontend-structure)
   - [Dependencies](#flutter-dependencies)
   - [State Management](#state-management)
   - [Screens & Views](#screens--views)
5. [User Roles & Permissions](#5-user-roles--permissions)
6. [Data Flow](#6-data-flow)
7. [Running the Project](#7-running-the-project)
8. [Default Seed Data](#8-default-seed-data)

---

## 1. Project Overview

**SkillPath** is a structured tech learning platform with two user roles:

| Role    | Capabilities |
|---------|-------------|
| **Admin** | Create/edit/delete courses and categories, manage users (block/activate), view analytics dashboard |
| **Student** | Browse and enroll in courses, watch video resources, complete module quizzes, track progress |

---

## 2. Architecture Diagram

```mermaid
graph TD
    A[Flutter App] -->|HTTP + JWT| B[Node.js Express Server]
    B --> C[(MongoDB Atlas)]
    B --> D[bcryptjs — Password Hashing]
    B --> E[jsonwebtoken — Auth Tokens]

    subgraph Frontend
        A --> F[AuthProvider]
        A --> G[CourseProvider]
        F --> H[Login / Signup / Reset]
        G --> I[Home Tab]
        G --> J[Search Tab]
        G --> K[My Learning Tab]
        G --> L[Admin Panel]
    end

    subgraph Backend
        B --> M[/api/auth]
        B --> N[/api/courses]
        B --> O[/api/progress]
        B --> P[/api/notifications]
    end
```

---

## 3. Backend Documentation

### Backend Tech Stack

| Technology | Version | Purpose |
|---|---|---|
| **Node.js** | LTS | JavaScript runtime |
| **Express.js** | ^4.19.2 | HTTP framework & routing |
| **MongoDB** | Atlas (Cloud) | NoSQL database |
| **Mongoose** | ^8.3.1 | MongoDB ODM |
| **bcryptjs** | ^2.4.3 | Password hashing |
| **jsonwebtoken** | ^9.0.2 | JWT auth tokens |
| **dotenv** | ^16.4.5 | Environment variable loader |
| **cors** | ^2.8.5 | Cross-Origin Resource Sharing |
| **nodemon** | ^3.1.0 | Dev auto-reload |

### Backend Structure

```
skillpath_backend/
├── server.js              # Entry point, Express setup, seeding
├── package.json           # Dependencies & scripts
├── .env                   # Environment variables (not committed)
├── config/
│   └── db.js              # MongoDB connection
├── middleware/
│   └── authMiddleware.js  # JWT protect() and authorize() guards
├── models/
│   ├── User.js            # User schema
│   ├── Category.js        # Category schema
│   ├── Course.js          # Course + Module + Quiz + Resource schemas
│   ├── Progress.js        # Student progress schema
│   └── Notification.js    # Notification schema
├── controllers/
│   ├── authController.js      # Register, Login, Me, Admin stats, Users
│   ├── courseController.js    # CRUD courses, categories, video redirect
│   ├── progressController.js  # Enroll, get progress, submit quiz
│   └── notificationController.js  # List notifications
└── routes/
    ├── authRoutes.js
    ├── courseRoutes.js
    ├── progressRoutes.js
    └── notificationRoutes.js
```

### Environment Variables

Create a `.env` file in `skillpath_backend/`:

```env
MONGO_URI=mongodb+srv://<user>:<pass>@cluster.mongodb.net/skillpath
JWT_SECRET=your_super_secret_key
JWT_EXPIRE=30d
PORT=5000
```

### Database Models

#### 🧑 User

| Field | Type | Notes |
|---|---|---|
| `name` | String | Required |
| `email` | String | Required, unique, validated |
| `password` | String | Min 6 chars, bcrypt-hashed, hidden from queries |
| `role` | String | `student` (default) or `admin` |
| `status` | String | `active` (default) or `blocked` |
| `createdAt` | Date | Auto-set |

#### 🗂 Category

| Field | Type | Notes |
|---|---|---|
| `name` | String | Required, unique |
| `description` | String | Optional |

#### 📖 Course

| Field | Type | Notes |
|---|---|---|
| `title` | String | Required |
| `categoryId` | ObjectId | Ref: `Category` |
| `difficultyTag` | String | `frontend`, `backend`, or `fullstack` |
| `modules` | `[ModuleSchema]` | Array of modules |

**ModuleSchema:**

| Field | Type | Notes |
|---|---|---|
| `title` | String | Required |
| `order` | Number | Sort order index |
| `resources` | `[ResourceSchema]` | Videos / Docs |
| `quiz` | `[QuizQuestionSchema]` | Module quiz questions |

**ResourceSchema:**

| Field | Type | Notes |
|---|---|---|
| `name` | String | Display name |
| `type` | String | `doc` or `video` |
| `link` | String | External URL |
| `description` | String | Optional |
| `estimatedMinutes` | Number | Optional |

**QuizQuestionSchema:**

| Field | Type | Notes |
|---|---|---|
| `question` | String | Required |
| `options` | [String] | Answer options |
| `correctOptionIndex` | Number | 0-based index |

#### 📊 Progress

| Field | Type | Notes |
|---|---|---|
| `userId` | ObjectId | Ref: `User` |
| `courseId` | ObjectId | Ref: `Course` |
| `completedModules` | [Number] | Indices of completed modules |
| `unlockedModules` | [Number] | Indices of unlocked modules, starts `[0]` |
| `quizScores` | Map<String, Number> | Key: `moduleIndex`, Value: score % |

> Unique compound index on `{userId, courseId}`.

---

### API Endpoints Reference

**Base URL:** `http://localhost:5000/api`

> 🔒 = Requires JWT Bearer token in `Authorization` header  
> 👑 = Admin only

#### Auth Routes — `/api/auth`

| Method | Path | Auth | Description |
|---|---|---|---|
| `POST` | `/register` | Public | Create new account |
| `POST` | `/login` | Public | Login and receive JWT |
| `GET` | `/me` | 🔒 | Get current user profile |
| `POST` | `/forgotpassword` | Public | Request password reset OTP |
| `PUT` | `/resetpassword/:resetToken` | Public | Reset password with token |
| `GET` | `/admin/stats` | 🔒 👑 | Get platform analytics |
| `GET` | `/users` | 🔒 👑 | List all users |
| `PUT` | `/users/:id/status` | 🔒 👑 | Block/activate a user |

#### Course Routes — `/api/courses`

| Method | Path | Auth | Description |
|---|---|---|---|
| `GET` | `/categories` | Public | List all categories |
| `POST` | `/categories` | 🔒 👑 | Create a category |
| `GET` | `/` | Public | List all courses (with filters) |
| `GET` | `/:id` | Public | Get single course by ID |
| `POST` | `/` | 🔒 👑 | Create a course |
| `PUT` | `/:id` | 🔒 👑 | Update a course |
| `DELETE` | `/:id` | 🔒 👑 | Delete a course |
| `GET` | `/:courseId/modules/:moduleIndex/video` | 🔒 | Redirect to video resource |

#### Progress Routes — `/api/progress`

| Method | Path | Auth | Description |
|---|---|---|---|
| `GET` | `/` | 🔒 | Get all progress records for current user |
| `GET` | `/:courseId` | 🔒 | Get progress for a specific course |
| `POST` | `/:courseId/enroll` | 🔒 | Enroll in a course |
| `POST` | `/:courseId/modules/:moduleIndex/quiz` | 🔒 | Submit quiz answers |

#### Notification Routes — `/api/notifications`

| Method | Path | Auth | Description |
|---|---|---|---|
| `GET` | `/` | 🔒 | List notifications for current user |

---

## 4. Frontend Documentation

### Frontend Tech Stack

| Technology | Version | Purpose |
|---|---|---|
| **Flutter** | SDK ^3.12.0 | Cross-platform UI framework |
| **Dart** | Bundled | Programming language |
| **provider** | ^6.1.2 | State management |
| **http** | ^1.2.1 | API networking |
| **url_launcher** | ^6.3.0 | Open links & YouTube videos |
| **google_fonts** | ^6.2.1 | Inter font family |
| **fl_chart** | ^0.68.0 | Admin analytics charts |
| **cupertino_icons** | ^1.0.8 | iOS-style icons |

### Frontend Structure

```
skillpath_frontend/lib/
├── main.dart                    # App entry, theme config, providers
├── constants/
│   ├── app_colors.dart          # Emerald green color palette
│   └── app_sizes.dart           # Spacing, padding, border constants
├── models/
│   ├── course_model.dart        # CourseModel, ModuleModel, ResourceModel, etc.
│   ├── progress_model.dart      # ProgressModel with unlock/complete helpers
│   ├── user_model.dart          # UserModel
│   └── notification_model.dart  # NotificationModel
├── services/
│   ├── api_service.dart         # HTTP client with JWT auth header
│   └── launcher_service.dart    # url_launcher wrapper
├── state/
│   ├── auth_provider.dart       # Login, logout, user session state
│   └── course_provider.dart     # Courses, progress, categories, admin data
└── views/
    ├── auth/
    │   ├── splash_screen.dart       # Auto-redirects based on auth state
    │   ├── login_screen.dart        # Email/password login form
    │   ├── signup_screen.dart       # Registration form
    │   ├── forgot_password_screen.dart  # Request OTP reset
    │   ├── otp_screen.dart          # Enter OTP code
    │   └── reset_password_screen.dart   # Set new password
    ├── admin/
    │   └── admin_panel_screen.dart  # Full admin panel with dark mode
    │       ├── Dashboard Tab        # Charts, stats, quick actions
    │       ├── Categories Tab       # Create/manage categories
    │       ├── Course Creator Tab   # Multi-step course wizard
    │       └── Profile Tab          # Admin account info
    └── dashboard/
        ├── student_main_screen.dart   # Main student shell with bottom nav + dark mode
        ├── home_tab.dart              # Welcome, resume learning, pathways, achievements
        ├── search_tab.dart            # Course search, filter by category/difficulty
        ├── notification_tab.dart      # Notifications list
        ├── profile_tab.dart           # Student profile, progress stats
        ├── module_learning_view.dart  # Module timeline, resources, quiz
        ├── certificate_screen.dart    # Completion certificate
        ├── course_catalog_screen.dart # Browse all courses
        └── student_dashboard.dart     # Alternate student overview
```

### Flutter Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.1.2       # State management (ChangeNotifier pattern)
  http: ^1.2.1            # API calls
  url_launcher: ^6.3.0    # Open external links
  google_fonts: ^6.2.1    # Inter / modern typography
  fl_chart: ^0.68.0       # Line/bar charts for admin dashboard
  cupertino_icons: ^1.0.8 # iOS icons
```

### State Management

The app uses the **Provider** pattern with two main providers:

#### `AuthProvider`
- Handles: login, logout, registration, session persistence (JWT in memory)
- Key state: `currentUser`, `token`, `isLoggedIn`
- Routes on login: `admin` → `AdminPanelScreen`, `student` → `StudentMainScreen`

#### `CourseProvider`
- Handles: fetching courses, categories, progress, notifications, admin stats
- Key methods:
  - `fetchCourses()` — loads public course list
  - `fetchProgress(courseId)` — loads a course's progress for the current student
  - `fetchUserProgressList()` — loads all progress records for current student
  - `enrollInCourse(courseId)` — enrolls student and creates progress record
  - `submitQuiz(courseId, moduleIndex, answers)` — submits quiz, unlocks next module on pass
  - `fetchAdminDashboardData()` — fetches platform-wide admin analytics

---

### Screens & Views

#### Auth Flow
```
SplashScreen → checks token
    ├── not logged in → LoginScreen
    │       └── ForgotPasswordScreen → OtpScreen → ResetPasswordScreen
    └── logged in
            ├── admin → AdminPanelScreen
            └── student → StudentMainScreen
```

#### Student Dashboard Tabs

| Tab | Index | File | Description |
|---|---|---|---|
| Home | 0 | `home_tab.dart` | Greeting, Resume card, Pathway cards, Achievements |
| Search | 1 | `search_tab.dart` | Search bar, category/difficulty filters, course cards |
| My Learning | 2 | `student_main_screen.dart` | Enrolled course cards with progress bars |
| Alerts | 3 | `notification_tab.dart` | System notifications list |
| Profile | 4 | `profile_tab.dart` | User info, stats, settings |

#### Module Learning View
The `ModuleLearningView` opens when a student taps a course card. It:
1. Checks if student is enrolled → shows **Enroll Now** screen if not
2. Shows a vertical **module timeline** with lock/unlock/complete states
3. Expandable modules contain **video/doc resource links** and a **multi-question quiz**
4. Submitting a quiz with ≥70% unlocks the next module
5. Completion triggers a **certificate screen**

#### Admin Panel
Full dark/light mode toggle. Tabs:
- **Dashboard** — Summary cards (users, courses, modules, pass rate) + registration trend line chart + course enrollment bar chart
- **Categories** — Create / list categories
- **Course Creator** — Multi-step wizard: step 1 (title/category), step 2 (modules), step 3 (resources per module), step 4 (quiz per module)
- **Profile** — Admin account details & logout

---

## 5. User Roles & Permissions

```
                ┌──────────────────────────────┐
                │         SkillPath Users       │
                └──────────────┬───────────────┘
                               │
          ┌────────────────────┴────────────────────┐
          ▼                                         ▼
   ┌─────────────┐                         ┌──────────────┐
   │   Student   │                         │    Admin     │
   ├─────────────┤                         ├──────────────┤
   │ Browse      │                         │ All student  │
   │ Courses     │                         │ permissions  │
   │ Enroll      │                         │ + CRUD       │
   │ Watch video │                         │ courses      │
   │ Take quizzes│                         │ + CRUD       │
   │ Track       │                         │ categories   │
   │ progress    │                         │ + Manage     │
   │ Earn certs  │                         │ users        │
   └─────────────┘                         │ + Analytics  │
                                           └──────────────┘
```

---

## 6. Data Flow

### Enrollment & Quiz Flow
```
Student taps course card
    → ModuleLearningView opens
    → fetchProgress(courseId) called
        → 404 / null returned → Enroll Now screen shown
        → 200 returned → Module timeline shown

Student taps Enroll Now
    → POST /api/progress/:courseId/enroll
    → Progress record created (unlockedModules: [0])
    → fetchProgress() called again → module timeline appears

Student completes quiz
    → POST /api/progress/:courseId/modules/:moduleIndex/quiz
    → Backend checks answers (score ≥ 70% = pass)
    → completedModules & unlockedModules updated in DB
    → Result dialog shown, next module unlocked
```

### Video Resource Flow
```
Student taps video resource
    → GET /api/courses/:courseId/modules/:moduleIndex/video (with JWT)
    → Backend verifies enrollment (implicitly via token)
    → Backend redirects to YouTube URL
    → App captures redirect URL
    → url_launcher opens YouTube app / browser
```

---

## 7. Running the Project

### Start the Backend
```bash
cd skillpath_backend
npm install
node server.js
# Server starts on port 5000
# MongoDB connects automatically on startup
# Database seeds default admin, categories, and a sample course
```

### Start the Flutter App
```bash
cd skillpath_frontend
flutter pub get
flutter run
# Runs on connected Android emulator or device
```

> **Note:** The Flutter app points to `http://10.0.2.2:5000/api` for Android emulators (which maps to localhost). Update `api_service.dart` if deploying to a real device or server.

---

## 8. Default Seed Data

When the server starts on an empty database, it automatically seeds:

### Default Admin Account
| Field | Value |
|---|---|
| Email | `admin@skillpath.com` |
| Password | `AdminPass123!` |
| Role | admin |

### Default Categories
- Frontend Development
- Backend Development
- Fullstack Development

### Default Sample Course
- **Title:** Introduction to Flutter
- **Category:** Frontend Development
- **Difficulty:** `frontend`
- **Modules:**
  1. Flutter Basics (with video + doc + 2-question quiz)
  2. State Management with Provider (with video + doc + 2-question quiz)

---

## Resources & External Services Used

| Resource | Purpose | URL |
|---|---|---|
| **MongoDB Atlas** | Cloud database | https://www.mongodb.com/atlas |
| **Unsplash** | Course card cover images | https://unsplash.com |
| **YouTube** | Video resources within courses | https://youtube.com |
| **Google Fonts (Inter)** | App typography | https://fonts.google.com |
| **Flutter Docs** | Default seeded resource | https://docs.flutter.dev |
| **pub.dev (Provider)** | Default seeded resource | https://pub.dev/packages/provider |

---

*Documentation generated for SkillPath v1.0.0 — © 2026*
