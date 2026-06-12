# SkillPath

SkillPath is a full-stack learning platform built with a Flutter frontend and a Node.js/Express backend.

It supports:

- Student registration and login
- Password reset flow
- Course browsing and enrollment
- Module quizzes and progress tracking
- Notifications
- Admin dashboard features for managing users, categories, and courses

## Project Structure

This repository contains two main apps:

- `skillpath_frontend` - Flutter client for mobile, web, desktop
- `skillpath_backend` - Express API with MongoDB models and seeded demo data

## Tech Stack

Frontend:

- Flutter
- Provider for state management
- HTTP for API requests
- Google Fonts
- `fl_chart` for dashboard charts
- `url_launcher` for opening external resources and deep links

Backend:

- Node.js
- Express
- MongoDB with Mongoose
- JWT authentication
- bcryptjs for password hashing
- CORS and dotenv

## Main Features

### Authentication

- Sign up and sign in
- Forgot password and reset password
- Role-based access for `student` and `admin`

### Student Experience

- Onboarding screens
- Course catalog
- Course detail and module learning
- Quiz submission and progress unlocking
- Certificates and notifications
- Profile and search tabs

### Admin Experience

- Admin dashboard
- User management
- Category and course management
- Statistics and charts

## How It Works

The Flutter app starts at `SplashScreen`, then moves through onboarding and authentication.

After login:

- Admin users are sent to the admin panel
- Student users are sent to the student dashboard

The frontend talks to the backend API through `ApiService`.

The backend exposes REST endpoints for:

- Auth
- Courses
- Progress
- Notifications

## Seed Data

When the backend starts, it seeds sample data if the database is empty.

Default demo admin:

- Email: `admin@skillpath.com`
- Password: `AdminPass123!`

It also seeds sample categories and a course called `Introduction to Flutter`.

## Setup

### 1. Start the backend

From `skillpath_backend`:

```bash
npm install
npm run dev
```

The backend expects a MongoDB connection in your environment configuration.

### 2. Start the Flutter app

From `skillpath_frontend`:

```bash
flutter pub get
flutter run
```

## Environment Notes

The frontend selects the API base URL based on platform:

- Web and desktop use `http://localhost:5000/api`
- Android emulator uses `http://10.0.2.2:5000/api`
- You can override this with `--dart-define=API_BASE_URL=...`

## API Overview

Common routes exposed by the backend:

- `POST /api/auth/register`
- `POST /api/auth/login`
- `POST /api/auth/forgotpassword`
- `PUT /api/auth/resetpassword/:resetToken`
- `GET /api/courses`
- `GET /api/courses/categories`
- `POST /api/progress/:courseId/enroll`
- `POST /api/progress/:courseId/modules/:moduleIndex/quiz`
- `GET /api/notifications`

## Folder Guide

Frontend highlights:

- `lib/main.dart` - app entry point and theme setup
- `lib/state` - providers for auth and course state
- `lib/views/auth` - login, signup, reset, and splash screens
- `lib/views/dashboard` - student learning screens
- `lib/views/admin` - admin panel and analytics
- `lib/services` - API and launcher helpers

Backend highlights:

- `server.js` - Express app entry point and database seeding
- `controllers` - request handling logic
- `models` - Mongoose schemas
- `routes` - API route definitions
- `middleware` - auth and role protection

## Short Explanation

SkillPath is a learning management app for developer education. Students can sign up, sign in, browse courses, complete modules, take quizzes, and track progress. Admins can manage content and users. The Flutter frontend handles the user interface, while the Express backend provides authentication, course data, progress tracking, and notifications through a REST API.

