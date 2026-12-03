import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/shared/shared.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/app/router/route_names.dart';

import '../controllers/auth_controller.dart';
import '../widgets/auth_form_header.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/or_divider.dart';
import '../widgets/social_sign_in_buttons.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    context.unfocus();
    if (!_formKey.currentState!.validate()) return;
    await ref.read(authControllerProvider.notifier).login(_email.text, _password.text);
  }

  @override
  Widget build(BuildContext context) {
    listenForAuthErrors(context, ref);
    final loading = ref.watch(authControllerProvider).isLoading;

    return AuthScaffold(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AuthFormHeader(title: 'Welcome back', subtitle: 'Log in to continue to Rentr'),
            const SizedBox(height: 24),
            AppTextField(
              controller: _email,
              hint: 'Email',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              validator: Validators.email,
            ),
            const SizedBox(height: 12),
            PasswordField(
              controller: _password,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              validator: (v) => Validators.required(v, 'Password'),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextLinkButton(
                label: 'Forgot password?',
                onPressed: () => context.push(RouteNames.forgotPassword),
              ),
            ),
            PrimaryButton(label: 'Log in', loading: loading, onPressed: _submit),
            const SizedBox(height: 20),
            const OrDivider(),
            const SizedBox(height: 20),
            SocialSignInButtons(
              enabled: !loading,
              onPressed: (p) => ref.read(authControllerProvider.notifier).signInWithSocial(p),
            ),
            const SizedBox(height: 8),
            TextLinkButton(
              label: 'New to Rentr? Create an account',
              onPressed: () => context.go(RouteNames.register),
            ),
            Text(
              AppStrings.termsNotice,
              textAlign: TextAlign.center,
              style: AppTextStyles.caption.copyWith(fontSize: 11.5),
            ),
          ],
        ),
      ),
    );
  }
}
