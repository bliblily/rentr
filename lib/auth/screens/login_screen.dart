import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/shared/shared.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/app/router/route_names.dart';

import '../controllers/auth_controller.dart';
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
    await ref
        .read(authControllerProvider.notifier)
        .login(_email.text, _password.text);
  }

  @override
  Widget build(BuildContext context) {
    listenForAuthErrors(context, ref);
    final loading = ref.watch(authControllerProvider).isLoading;
    final inheritedTheme = Theme.of(context);
    final loginBorderRadius = BorderRadius.circular(20);
    final loginBorder = OutlineInputBorder(
      borderRadius: loginBorderRadius,
      borderSide: const BorderSide(color: AppColors.fieldBorder),
    );
    final loginInputTheme = inheritedTheme.inputDecorationTheme.copyWith(
      border: loginBorder,
      enabledBorder: loginBorder,
      focusedBorder: OutlineInputBorder(
        borderRadius: loginBorderRadius,
        borderSide: const BorderSide(color: AppColors.ink, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: loginBorderRadius,
        borderSide: const BorderSide(color: AppColors.danger),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: loginBorderRadius,
        borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
      ),
    );

    const headerHeight = 195.0;
    return Scaffold(
      backgroundColor: AppColors.neutralBg,
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: headerHeight,
                  child: Stack(
                    children: [
                      const Positioned.fill(
                        child: ColoredBox(color: AppColors.ink),
                      ),
                      Positioned(
                        right: -28,
                        top: -38,
                        child: Container(
                          width: 118,
                          height: 118,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.06),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 40,
                        bottom: -46,
                        child: Container(
                          width: 92,
                          height: 92,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.04),
                          ),
                        ),
                      ),
                      SafeArea(
                        bottom: false,
                        child: Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SvgPicture.asset(
                                'assets/images/rentr_logo.svg',
                                width: 56,
                                height: 56,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Rentr',
                                style: AppTextStyles.logo(
                                  size: 34,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Transform.translate(
                  offset: const Offset(0, -28),
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight > headerHeight
                          ? constraints.maxHeight - headerHeight
                          : 0,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(32),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.fromLTRB(22, 27, 22, 32),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Theme(
                          data: inheritedTheme.copyWith(
                            inputDecorationTheme: loginInputTheme,
                          ),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Welcome back',
                                  style: AppTextStyles.screenTitle.copyWith(
                                    fontSize: 24,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Log in to continue to Rentr',
                                  style: AppTextStyles.caption,
                                ),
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
                                  validator: (v) =>
                                      Validators.required(v, 'Password'),
                                ),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextLinkButton(
                                    label: 'Forgot password?',
                                    onPressed: () =>
                                        context.push(RouteNames.forgotPassword),
                                  ),
                                ),
                                PrimaryButton(
                                  label: 'Log in',
                                  loading: loading,
                                  onPressed: _submit,
                                ),
                                const SizedBox(height: 20),
                                const OrDivider(),
                                const SizedBox(height: 20),
                                SocialSignInButtons(
                                  enabled: !loading,
                                  onPressed: (p) => ref
                                      .read(authControllerProvider.notifier)
                                      .signInWithSocial(p),
                                ),
                                const SizedBox(height: 8),
                                TextLinkButton(
                                  label: 'New to Rentr? Create an account',
                                  onPressed: () =>
                                      context.go(RouteNames.register),
                                ),
                                Text(
                                  AppStrings.termsNotice,
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.caption.copyWith(
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
