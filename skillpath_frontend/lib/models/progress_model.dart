class ProgressModel {
  final String id;
  final String userId;
  final String courseId;
  final List<int> completedModules;
  final List<int> unlockedModules;
  final Map<int, int> quizScores; // ModuleIndex -> Score percentage

  ProgressModel({
    required this.id,
    required this.userId,
    required this.courseId,
    required this.completedModules,
    required this.unlockedModules,
    required this.quizScores,
  });

  factory ProgressModel.fromJson(Map<String, dynamic> json) {
    // Parse completedModules
    final completed = List<int>.from(json['completedModules'] ?? []);
    // Parse unlockedModules
    final unlocked = List<int>.from(json['unlockedModules'] ?? []);
    
    // Parse quizScores
    final Map<int, int> scoresMap = {};
    if (json['quizScores'] != null && json['quizScores'] is Map) {
      (json['quizScores'] as Map).forEach((key, value) {
        final parsedKey = int.tryParse(key.toString());
        final parsedVal = int.tryParse(value.toString());
        if (parsedKey != null && parsedVal != null) {
          scoresMap[parsedKey] = parsedVal;
        }
      });
    }

    return ProgressModel(
      id: json['_id'] ?? json['id'] ?? '',
      userId: json['userId'] ?? '',
      courseId: json['courseId'] ?? '',
      completedModules: completed,
      unlockedModules: unlocked,
      quizScores: scoresMap,
    );
  }

  bool isModuleUnlocked(int index) => unlockedModules.contains(index);
  bool isModuleCompleted(int index) => completedModules.contains(index);
  
  int? getModuleScore(int index) => quizScores[index];
}
