import 'package:flutter/widgets.dart';
import 'package:resepku_app/dependencies/dependencies.dart';

import '../../index.dart';

class AppAlice {
  AppAlice() {
    init();
  }
  final _alice = Alice();

  void init() {
    setNavigatorKey(router.configuration.navigatorKey);
  }

  /// Set custom navigation key. This will help if there's route library.
  void setNavigatorKey(GlobalKey<NavigatorState> navigatorKey) {
    _alice.setNavigatorKey(navigatorKey);
  }

  /// Get Dio interceptor which should be applied to Dio instance.
  AliceDioInterceptor getDioInterceptor() {
    return _alice.getDioInterceptor();
  }

  void showInspector() => _alice.showInspector();
}
