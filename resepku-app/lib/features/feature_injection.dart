import 'auth/auth_injection.dart';
import 'login/login_injection.dart';

class FeatureInjection {
  const FeatureInjection._();

  static Future<void> init() async {
    await Future.wait([AuthInjection.init(), LoginInjection.init()]);
  }
}
