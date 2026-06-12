class CategoryModel {
  final String id;
  final String name;
  final String description;

  CategoryModel({
    required this.id,
    required this.name,
    required this.description,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
    );
  }
}

class ResourceModel {
  final String name;
  final String type; // 'doc' or 'video'
  final String link;
  final String? description;
  final int? estimatedMinutes;

  ResourceModel({
    required this.name,
    required this.type,
    required this.link,
    this.description,
    this.estimatedMinutes,
  });

  factory ResourceModel.fromJson(Map<String, dynamic> json) {
    return ResourceModel(
      name: json['name'] ?? '',
      type: json['type'] ?? 'doc',
      link: json['link'] ?? '',
      description: json['description'],
      estimatedMinutes: json['estimatedMinutes'] != null
          ? int.tryParse(json['estimatedMinutes'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'type': type,
      'link': link,
      if (description != null) 'description': description,
      if (estimatedMinutes != null) 'estimatedMinutes': estimatedMinutes,
    };
  }
}

class QuizQuestionModel {
  final String question;
  final List<String> options;
  final int correctOptionIndex;

  QuizQuestionModel({
    required this.question,
    required this.options,
    required this.correctOptionIndex,
  });

  factory QuizQuestionModel.fromJson(Map<String, dynamic> json) {
    return QuizQuestionModel(
      question: json['question'] ?? '',
      options: List<String>.from(json['options'] ?? []),
      correctOptionIndex: json['correctOptionIndex'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'question': question,
      'options': options,
      'correctOptionIndex': correctOptionIndex,
    };
  }
}

class ModuleModel {
  final String title;
  final int order;
  final List<ResourceModel> resources;
  final List<QuizQuestionModel> quiz;

  ModuleModel({
    required this.title,
    required this.order,
    required this.resources,
    required this.quiz,
  });

  factory ModuleModel.fromJson(Map<String, dynamic> json) {
    return ModuleModel(
      title: json['title'] ?? '',
      order: json['order'] ?? 0,
      resources: (json['resources'] as List? ?? [])
          .map((r) => ResourceModel.fromJson(r))
          .toList(),
      quiz: (json['quiz'] as List? ?? [])
          .map((q) => QuizQuestionModel.fromJson(q))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'order': order,
      'resources': resources.map((r) => r.toJson()).toList(),
      'quiz': quiz.map((q) => q.toJson()).toList(),
    };
  }
}

class CourseModel {
  final String id;
  final String title;
  final String categoryId;
  final String categoryName;
  final String difficultyTag; // 'frontend', 'backend', 'fullstack'
  final List<ModuleModel> modules;

  CourseModel({
    required this.id,
    required this.title,
    required this.categoryId,
    required this.categoryName,
    required this.difficultyTag,
    required this.modules,
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    // Check populated category or just string
    String catId = '';
    String catName = '';
    if (json['categoryId'] != null) {
      if (json['categoryId'] is Map) {
        catId = json['categoryId']['_id'] ?? '';
        catName = json['categoryId']['name'] ?? '';
      } else {
        catId = json['categoryId'].toString();
        catName = json['categoryName'] ?? 'General';
      }
    }

    return CourseModel(
      id: json['_id'] ?? json['id'] ?? '',
      title: json['title'] ?? '',
      categoryId: catId,
      categoryName: catName,
      difficultyTag: json['difficultyTag'] ?? 'frontend',
      modules: (json['modules'] as List? ?? [])
          .map((m) => ModuleModel.fromJson(m))
          .toList(),
    );
  }
}
