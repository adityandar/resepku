abstract class AppPackageInfo {
  Future<String> getAppName();
  Future<String> getPackageName();
  Future<String> getVersion();
  Future<String> getBuildNumber();
}
