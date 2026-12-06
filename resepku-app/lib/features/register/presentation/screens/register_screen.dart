import 'package:flutter/material.dart';
import 'package:resepku_app/core/index.dart';
import 'package:resepku_app/dependencies/dependencies.dart';
import 'package:resepku_app/shared/index.dart';

import '../view_models/index.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => di<RegisterCubit>(),
      child: RegisterView(),
    );
  }
}

class RegisterView extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocPresentationListener<RegisterCubit, FormSubmissionEvent>(
      listener: (context, event) => FormSubmissionEventListener.listen(
        context,
        event,
        onSuccess: di<SessionCubit>().load,
      ),
      child: Scaffold(
        appBar: AppBar(title: Text('Register')),
        bottomNavigationBar: AppVersionText.bottomScreen(),
        body: SingleChildScrollView(
          padding: AppSpacing.screenPadding,
          child: Column(
            spacing: AppSpacing.md,
            children: [
              RspTextFormField(
                labelText: 'Full Name',
                onChanged: context.read<RegisterCubit>().onNameChanged,
                forceErrorText: context.select<RegisterCubit, String?>(
                  (c) => c.state.name.displayErrorText,
                ),
              ),
              RspTextFormField(
                labelText: 'Email',
                onChanged: context.read<RegisterCubit>().onEmailChanged,
                forceErrorText: context.select<RegisterCubit, String?>(
                  (c) => c.state.email.displayErrorText,
                ),
              ),
              RspTextFormField(
                labelText: 'Password',
                onChanged: context.read<RegisterCubit>().onPasswordChanged,
                obscurable: true,
                obscureText: context.select<RegisterCubit, bool>(
                  (c) => c.state.obscurePassword,
                ),
                changeObscure: context.read<RegisterCubit>().changeObscure,
                forceErrorText: context.select<RegisterCubit, String?>(
                  (c) => c.state.password.displayErrorText,
                ),
              ),
              RspTextFormField(
                labelText: 'Confirm Password',
                onChanged: context.read<RegisterCubit>().onNameChanged,
                obscurable: true,
                obscureText: context.select<RegisterCubit, bool>(
                  (c) => c.state.obscurePassword,
                ),
                changeObscure: context.read<RegisterCubit>().changeObscure,
                forceErrorText: context.select<RegisterCubit, String?>(
                  (c) => c.state.confirmPassword.displayErrorText,
                ),
              ),
              Gap(AppSpacing.xl),
              RspElevatedButton(
                onPressed: context.read<RegisterCubit>().submitRegister,
                loading: context.select<RegisterCubit, bool>(
                  (cubit) => cubit.state.submitState.isLoading,
                ),
                label: 'Register',
              ),
              TextButton(
                onPressed: () {
                  context.push(AppRoutes.login);
                },
                child: Text('Already have an Account? Login here'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
