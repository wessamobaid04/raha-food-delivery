import 'package:flutter/foundation.dart';

abstract final class ApiConfig {
  /// Set with `flutter run --dart-define=API_BASE_URL=http://192.168.1.10:5000`
  /// when testing on a physical device or against a deployed server.
  static const _override = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;
    // The Android emulator reaches the host machine through 10.0.2.2;
    // 127.0.0.1 would point at the emulator itself.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5000';
    }
    return 'http://127.0.0.1:5000';
  }

  static const timeout = Duration(seconds: 15);
}
