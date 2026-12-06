import 'package:flutter/material.dart';
import 'package:resepku_app/core/index.dart';
import 'package:resepku_app/dependencies/dependencies.dart';
import 'package:resepku_app/features/index.dart';
import 'package:resepku_app/shared/index.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: AppVersionText.bottomScreen(),
      body: SizedBox(
        width: context.screenWidth,
        child: Column(
          mainAxisSize: .max,
          mainAxisAlignment: .center,
          crossAxisAlignment: .center,
          children: [
            Text('Home Screen'),
            Gap(AppSpacing.lg),
            RspElevatedButton(
              onPressed: () async {
                // TODO(adityandar): clean up after testing
                await di<RemoveLocalUserAndToken>().call();
                di<SessionCubit>().load();
              },
              label: 'Logout',
            ),
          ],
        ),
      ),
    );
  }
}
