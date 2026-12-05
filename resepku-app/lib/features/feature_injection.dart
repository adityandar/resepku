import 'auth/auth_injection.dart';

class FeatureInjection {
  const FeatureInjection._();

  static Future<void> init() async {
    await Future.wait([AuthInjection.init()]);
  }
}
