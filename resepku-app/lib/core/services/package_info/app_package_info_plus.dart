import 'package:resepku_app/dependencies/dependencies.dart';

import 'index.dart';

class AppPackageInfoPlus implements AppPackageInfo {
  AppPackageInfoPlus() {
    _init();
  }

  PackageInfo? _packageInfo;

  Future<void> _init() async {
    _packageInfo = await PackageInfo.fromPlatform();
  }

  Future<void> _guard() async {
    if (_packageInfo == null) {
      await _init();
    }
  }

  @override
  Future<String> getAppName() async {
    await _guard();
    return _packageInfo?.appName ?? '';
  }

  @override
  Future<String> getPackageName() async {
    await _guard();
    return _packageInfo?.packageName ?? '';
  }

  @override
  Future<String> getVersion() async {
    await _guard();
    return _packageInfo?.version ?? '';
  }

  @override
  Future<String> getBuildNumber() async {
    await _guard();
    return _packageInfo?.buildNumber ?? '';
  }
}
