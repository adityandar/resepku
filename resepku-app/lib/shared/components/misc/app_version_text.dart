import 'package:flutter/material.dart';
import 'package:resepku_app/core/index.dart';

class AppVersionText extends StatefulWidget {
  const new({super.key});

  @override
  State<AppVersionText> createState() => _AppVersionTextState();
}

class _AppVersionTextState extends State<AppVersionText> {
  var _version = '';

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final version = await di<AppPackageInfo>().getVersion();
    final buildNumber = await di<AppPackageInfo>().getBuildNumber();

    setState(() {
      _version = '$version ($buildNumber)';
    });
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(onTap: di<AppAlice>().showInspector, child: Text(_version));
  }
}
