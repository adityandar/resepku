import 'package:flutter/material.dart';
import 'package:resepku_app/core/index.dart';
import 'package:resepku_app/dependencies/dependencies.dart';
import 'package:resepku_app/shared/index.dart';

class MainApp extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: di<SessionCubit>(),
      child: BlocPresentationListener<SessionCubit, SessionCubitEvent>(
        listener: SessionEventListener.listen,
        child: MaterialApp.router(routerConfig: router, theme: AppTheme.theme),
      ),
    );
  }
}
