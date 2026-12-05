import 'package:flutter/material.dart';
import 'package:resepku_app/core/index.dart';
import 'package:resepku_app/dependencies/dependencies.dart';
import 'package:resepku_app/shared/components/misc/app_version_text.dart';
import 'package:resepku_app/shared/index.dart';

class SplashScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    di<SessionCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SizedBox(
            width: context.screenWidth,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Assets.appIcon.iconTransparent.image(
                  width: MediaQuery.of(context).size.width * 0.5,
                ),
                Gap(AppSpacing.md),
                CircularProgressIndicator.adaptive(),
              ],
            ),
          ),
          Positioned(
            bottom: AppSpacing.xl,
            child: SizedBox(
              width: context.screenWidth,
              child: Center(child: AppVersionText()),
            ),
          ),
        ],
      ),
    );
  }
}
