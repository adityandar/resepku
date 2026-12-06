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
    return BlocPresentationListener<LoginCubit, FormSubmissionEvent>(
      listener: (context, event) => FormSubmissionEventListener.listen(
        context,
        event,
        onSuccess: di<SessionCubit>().load,
      ),
      child: Scaffold(
        appBar: AppBar(title: Text('Login')),
        bottomNavigationBar: AppVersionText.bottomScreen(),
        body: SingleChildScrollView(
          padding: AppSpacing.screenPadding,
          child: Column(
            spacing: AppSpacing.md,
            children: [
              RspTextFormField(
                labelText: 'Email',
                onChanged: context.read<LoginCubit>().onEmailChanged,
                forceErrorText: context.select<LoginCubit, String?>(
                  (c) => c.state.email.displayErrorText,
                ),
              ),
              RspTextFormField(
                labelText: 'Password',
                onChanged: context.read<LoginCubit>().onPasswordChanged,
                obscurable: true,
                obscureText: context.select<LoginCubit, bool>(
                  (c) => c.state.obscurePassword,
                ),
                changeObscure: context.read<LoginCubit>().changeObscure,
                forceErrorText: context.select<LoginCubit, String?>(
                  (c) => c.state.password.displayErrorText,
                ),
              ),
              Gap(AppSpacing.xl),
              RspElevatedButton(
                onPressed: context.read<LoginCubit>().submitLogin,
                loading: context.select<LoginCubit, bool>(
                  (cubit) => cubit.state.submitState.isLoading,
                ),
                label: 'Login',
              ),
              TextButton(
                onPressed: () {
                  context.push(AppRoutes.register);
                },
                child: Text('Don\'t have an Account? Sign up here'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
