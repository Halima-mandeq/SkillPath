import 'package:flutter/material.dart';
import '../models/course_model.dart';
import '../models/progress_model.dart';
import '../models/user_model.dart';
import '../models/notification_model.dart';
import '../services/api_service.dart';

class CourseProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<CourseModel> _courses = [];
  List<CategoryModel> _categories = [];
  final Map<String, ProgressModel> _progressMap = {}; // courseId -> Progress
  List<UserModel> _users = []; // For Admin
  List<NotificationModel> _notifications = [];
  bool _isLoading = false;
  String? _errorMessage;
  Map<String, dynamic> _adminStats = {
    'totalUsers': 0,
    'activeCourses': 0,
    'totalModules': 0,
    'quizzesTaken': 0,
    'passRate': 0,
    'completionRate': 0,
  };
  List<Map<String, dynamic>> _adminUserList = [];

  List<CourseModel> get courses => _courses;
  List<CategoryModel> get categories => _categories;
  Map<String, ProgressModel> get progressMap => _progressMap;
  List<UserModel> get users => _users;
  List<NotificationModel> get notifications => _notifications;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic> get adminStats => _adminStats;
  List<Map<String, dynamic>> get adminUserList => _adminUserList;

  List<Map<String, dynamic>> get registrationTrend {
    if (_adminStats['registrationTrend'] != null) {
      return List<Map<String, dynamic>>.from(
        (_adminStats['registrationTrend'] as List).map((e) => Map<String, dynamic>.from(e)),
      );
    }
    return [];
  }

  List<Map<String, dynamic>> get courseEnrollments {
    if (_adminStats['courseEnrollments'] != null) {
      return List<Map<String, dynamic>>.from(
        (_adminStats['courseEnrollments'] as List).map((e) => Map<String, dynamic>.from(e)),
      );
    }
    return [];
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> fetchCategories() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.get(
        '/courses/categories',
        requireAuth: false,
      );
      final data = _apiService.processResponse(response);

      _categories = (data['categories'] as List)
          .map((c) => CategoryModel.fromJson(c))
          .toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
    }
  }

  Future<void> fetchCourses({String? categoryId, String? difficultyTag}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String query = '';
      final params = <String>[];
      if (categoryId != null && categoryId.isNotEmpty) {
        params.add('categoryId=$categoryId');
      }
      if (difficultyTag != null && difficultyTag.isNotEmpty) {
        params.add('difficultyTag=$difficultyTag');
      }
      if (params.isNotEmpty) {
        query = '?${params.join('&')}';
      }

      final response = await _apiService.get(
        '/courses$query',
        requireAuth: false,
      );
      final data = _apiService.processResponse(response);

      _courses = (data['courses'] as List)
          .map((c) => CourseModel.fromJson(c))
          .toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
    }
  }

  Future<ProgressModel?> fetchProgress(String courseId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/progress/$courseId');
      final data = _apiService.processResponse(response);

      final progress = ProgressModel.fromJson(data['progress']);
      _progressMap[courseId] = progress;

      _isLoading = false;
      notifyListeners();
      return progress;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  Future<Map<String, dynamic>?> submitQuiz(
    String courseId,
    int moduleIndex,
    List<int> answers,
  ) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.post(
        '/progress/$courseId/modules/$moduleIndex/quiz',
        {'answers': answers},
      );
      final data = _apiService.processResponse(response);

      final progress = ProgressModel.fromJson(data['progress']);
      _progressMap[courseId] = progress;

      _isLoading = false;
      notifyListeners();

      return {
        'passed': data['passed'],
        'score': data['score'],
        'correctCount': data['correctCount'],
        'totalQuestions': data['totalQuestions'],
      };
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  // --- ADMIN METHODS ---

  Future<void> fetchUsers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/auth/users');
      final data = _apiService.processResponse(response);

      _users = (data['users'] as List)
          .map((u) => UserModel.fromJson(u))
          .toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
    }
  }

  Future<void> fetchAdminDashboardData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/auth/admin/stats');
      final data = _apiService.processResponse(response);

      _adminStats = Map<String, dynamic>.from(data['stats']);
      _adminUserList = List<Map<String, dynamic>>.from(data['userList']);
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
    }
  }

  Future<bool> updateUserStatus(String userId, String status) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.put('/auth/users/$userId/status', {
        'status': status,
      });
      _apiService.processResponse(response);

      // Update in local users list
      final index = _users.indexWhere((u) => u.id == userId);
      if (index != -1) {
        final existing = _users[index];
        _users[index] = UserModel(
          id: existing.id,
          name: existing.name,
          email: existing.email,
          role: existing.role,
          status: status,
        );
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> createCategory(String name, String description) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.post('/courses/categories', {
        'name': name,
        'description': description,
      });
      _apiService.processResponse(response);

      await fetchCategories();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> createCourse(
    String title,
    String categoryId,
    String difficultyTag,
    List<ModuleModel> modules,
  ) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.post('/courses', {
        'title': title,
        'categoryId': categoryId,
        'difficultyTag': difficultyTag,
        'modules': modules.map((m) => m.toJson()).toList(),
      });
      _apiService.processResponse(response);

      await fetchCourses();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteCourse(String courseId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.delete('/courses/$courseId');
      _apiService.processResponse(response);

      _courses.removeWhere((c) => c.id == courseId);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<void> fetchUserProgressList() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/progress');
      final data = _apiService.processResponse(response);

      _progressMap.clear();
      if (data['progress'] != null) {
        for (var p in data['progress']) {
          final progress = ProgressModel.fromJson(p);
          _progressMap[progress.courseId] = progress;
        }
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
    }
  }

  Future<ProgressModel?> enrollInCourse(String courseId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.post('/progress/$courseId/enroll', {});
      final data = _apiService.processResponse(response);

      final progress = ProgressModel.fromJson(data['progress']);
      _progressMap[courseId] = progress;

      _isLoading = false;
      notifyListeners();
      return progress;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  Future<void> fetchNotifications() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/notifications');
      final data = _apiService.processResponse(response);

      _notifications = (data['notifications'] as List)
          .map((n) => NotificationModel.fromJson(n))
          .toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
    }
  }

  Future<void> markNotificationsRead() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.put('/notifications/mark-read', {});
      _apiService.processResponse(response);

      // Locally mark all as read
      _notifications = _notifications
          .map((n) => NotificationModel(
                id: n.id,
                title: n.title,
                body: n.body,
                type: n.type,
                isRead: true,
                createdAt: n.createdAt,
              ))
          .toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
    }
  }

  Future<bool> updateCourse(
    String courseId,
    String title,
    String categoryId,
    String difficultyTag,
    List<ModuleModel> modules,
  ) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.put('/courses/$courseId', {
        'title': title,
        'categoryId': categoryId,
        'difficultyTag': difficultyTag,
        'modules': modules.map((m) => m.toJson()).toList(),
      });
      _apiService.processResponse(response);

      await fetchCourses();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}
