# Dashboard Database Integration & Admin Quiz/Course Editing Implementation Plan

This plan details the implementation of database-backed features for the SkillPath digital learning platform. It removes all mock elements on both the student and admin dashboards, establishes a true course enrollment model, builds a real MongoDB-saved notification system, and creates a full course/quiz editor for administrators.

## User Review Required

> [!IMPORTANT]
> - **Real Enrollment**: Students will no longer be auto-enrolled in all courses. They must click "Enroll Now" from the Course Catalog. This creates a `Progress` document in MongoDB.
> - **Database Notifications**: Real notifications will be created in MongoDB on events like registration, course creation, passing quizzes, and completing courses.
> - **Admin Quiz / Course Editing**: The admin can now select "Edit" on any course in the admin dashboard. This redirects to the Course Builder tab in edit mode, loading all current modules, resource URLs, and quizzes. The admin can then add/remove/edit quizzes and submit updates to the database in a single PUT request.

## Proposed Changes

---

### 1. Backend Database & API Modifications (`/skillpath_backend`)

#### [NEW] [Notification.js](file:///e:/flutter/skillpath_backend/models/Notification.js)
- Define the `Notification` schema to store `userId`, `title`, `body`, `type` (`success`, `info`, `warning`), `isRead`, and `createdAt`.

#### [NEW] [notificationController.js](file:///e:/flutter/skillpath_backend/controllers/notificationController.js)
- `getUserNotifications`: Retrieves notifications for the logged-in user.
- `markAllRead`: Marks all notifications of the user as read.

#### [NEW] [notificationRoutes.js](file:///e:/flutter/skillpath_backend/routes/notificationRoutes.js)
- Register notification endpoints under `/api/notifications` protected by authentication middleware.

#### [MODIFY] [server.js](file:///e:/flutter/skillpath_backend/server.js)
- Mount `/api/notifications` route.

#### [MODIFY] [progressController.js](file:///e:/flutter/skillpath_backend/controllers/progressController.js)
- **`getProgress`**: Do not auto-create progress records. Return `null` if no progress is found, indicating the user has not enrolled yet.
- **`enrollInCourse`** [NEW]: Endpoint to create a `Progress` record when a student decides to enroll in a course.
- **`getUserProgressList`** [NEW]: Retrieve all progress records of the logged-in user to avoid loading them in N separate HTTP requests.
- **`submitQuiz`**: Create real notification database entries on quiz completion:
  - "Quiz Passed Successfully! ✓"
  - "Certificate Unlocked! 🎓" (if the course is fully completed).

#### [MODIFY] [progressRoutes.js](file:///e:/flutter/skillpath_backend/routes/progressRoutes.js)
- Register GET `/` (retrieve progress list) and POST `/:courseId/enroll` routes.

#### [MODIFY] [authController.js](file:///e:/flutter/skillpath_backend/controllers/authController.js)
- Create a "Welcome to SkillPath! 🌱" database notification upon user registration.

#### [MODIFY] [courseController.js](file:///e:/flutter/skillpath_backend/controllers/courseController.js)
- Create a "New Course Available! 🚀" database notification for all students when a new course is created.

---

### 2. Frontend Flutter Mobile Refactoring (`/skillpath_frontend`)

#### [NEW] [notification_model.dart](file:///e:/flutter/skillpath_frontend/lib/models/notification_model.dart)
- Model representing the real database notifications.

#### [MODIFY] [course_provider.dart](file:///e:/flutter/skillpath_frontend/lib/state/course_provider.dart)
- **Enrollment & Progress**: Add `fetchUserProgressList()` and `enrollInCourse(String courseId)` to handle real enrollments.
- **Notifications**: Add `_notifications` list, `fetchNotifications()`, and `markNotificationsRead()` methods.
- **Course Updates**: Add `updateCourse(String courseId, ...)` to perform full updates on courses, modules, resources (URLs), and quizzes in a single API function call.

#### [MODIFY] [student_main_screen.dart](file:///e:/flutter/skillpath_frontend/lib/views/dashboard/student_main_screen.dart)
- Refactor `_loadData` to fetch the complete user progress list and notifications using single requests instead of looping and triggering auto-enrollments.

#### [MODIFY] [home_tab.dart](file:///e:/flutter/skillpath_frontend/lib/views/dashboard/home_tab.dart)
- Refactor progress detection and continue learning cards to reflect real user-enrolled progress.

#### [MODIFY] [course_catalog_screen.dart](file:///e:/flutter/skillpath_frontend/lib/views/dashboard/course_catalog_screen.dart)
- Trigger `enrollInCourse` when a user clicks "Enroll Now".

#### [MODIFY] [notification_tab.dart](file:///e:/flutter/skillpath_frontend/lib/views/dashboard/notification_tab.dart)
- Bind notifications view to real database-backed notification data from `CourseProvider` and add a working "Mark all read" button.

#### [MODIFY] [admin_panel_screen.dart](file:///e:/flutter/skillpath_frontend/lib/views/admin/admin_panel_screen.dart)
- Replace mock "Edit" button behavior with a fully functioning editor:
  - Clicking "Edit" sets the editor mode, pre-fills course details, modules, resources, and quizzes.
  - Updates are saved using the new `updateCourse` provider method.
- Remove hardcoded "+12 this week" static text or replace with dynamic computations from the database.

## Verification Plan

### Automated Verification
- Backend tests or startup validation: `npm run dev` to start the Node.js/Express database server and verify database connection.
- Flutter compilation and run: `flutter run` on the user device or simulator.

### Manual Verification
1. **Enrollment Flow**: Sign in as a student, browse Course Catalog, verify "Enroll Now" adds the course to "My Learning" dashboard and creates progress in MongoDB.
2. **Notification Flow**: Verify a welcome notification is created on signup. Pass a quiz and verify a success notification is created.
3. **Admin Quiz / Course Editing**: Sign in as admin, edit a course, add/update a quiz/URL in a module, save it, log in as student, take the quiz, and verify it updates in real time.
