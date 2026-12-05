import 'package:flutter/material.dart';
import 'package:resepku_app/core/index.dart';
import 'package:resepku_app/dependencies/dependencies.dart';
import 'package:resepku_app/shared/index.dart';

import '../view_models/index.dart';

class LoginScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => di<LoginCubit>(),
      child: LoginView(),
    );
  }
}

class LoginView extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocPresentationListener<LoginCubit, LoginCubitEvent>(
      listener: LoginEventListener.listen,
      child: Scaffold(
        appBar: AppBar(title: Text('Login')),
        bottomNavigationBar: Column(
          mainAxisSize: .min,
          children: [AppVersionText(), Gap(AppSpacing.lg)],
        ),
        body: SingleChildScrollView(
          padding: AppSpacing.screenPadding,
          child: Column(
            children: [
              TextFormField(
                decoration: InputDecoration(labelText: 'Email'),
                onChanged: context.read<LoginCubit>().onEmailChanged,
                forceErrorText: context.select<LoginCubit, String?>(
                  (c) => c.state.email.displayErrorText,
                ),
              ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Password'),
                onChanged: context.read<LoginCubit>().onPasswordChanged,
                forceErrorText: context.select<LoginCubit, String?>(
                  (c) => c.state.password.displayErrorText,
                ),
              ),
              Gap(AppSpacing.xxl),
              RspElevatedButton(
                onPressed: context.read<LoginCubit>().submitLogin,
                label: 'Login',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
