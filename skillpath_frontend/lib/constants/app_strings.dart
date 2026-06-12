import 'package:flutter/foundation.dart';

class AppStrings {
  static const String appName = 'SkillPath';

  // Onboarding messages
  static const String obTitle1 = 'Welcome to SkillPath';
  static const String obSub1 =
      'Embark on a customized learning journey designed to build real-world developer skills.';
  static const String obTitle2 = 'Locked Progression';
  static const String obSub2 =
      'Complete quizzes and earn passing marks to unlock subsequent learning modules.';
  static const String obTitle3 = 'Native Resources';
  static const String obSub3 =
      'Access curated documentation and watch YouTube tutorials with deep link redirection.';

  // Storage / Session Keys
  static const String tokenKey = 'sp_token';
  static const String userKey = 'sp_user';
  static const String onboardingCompletedKey = 'sp_onboarding_completed';

  // Picks a local-dev API host based on platform.
  // - Web/desktop: localhost works when the backend runs on the same machine.
  // - Android emulator: 10.0.2.2 maps back to the host machine.
  // - Physical devices: pass `--dart-define=API_BASE_URL=http://<your-ip>:5000/api`
  //   or update the fallback below to match your LAN address.
  static String get apiBaseUrl {
    const override = String.fromEnvironment('API_BASE_URL');
    if (override.isNotEmpty) {
      return override;
    }

    if (kIsWeb) {
      return 'http://localhost:5000/api';
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'http://10.0.2.2:5000/api';
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        return 'http://localhost:5000/api';
    }
  }
}
