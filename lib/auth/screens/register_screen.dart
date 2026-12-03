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

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  UserRole _role = UserRole.tenant;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    context.unfocus();
    if (!_formKey.currentState!.validate()) return;
    await ref.read(authControllerProvider.notifier).register(
          name: _name.text.trim(),
          email: _email.text,
          password: _password.text,
          role: _role,
        );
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
            const AuthFormHeader(
              title: 'Create your account',
              subtitle: 'Find a room or manage your boarding houses',
            ),
            const SizedBox(height: 24),
            AppTextField(
              controller: _name,
              hint: 'Full name',
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              validator: (v) => Validators.required(v, 'Name'),
            ),
            const SizedBox(height: 12),
            SegmentedToggle<UserRole>(
              options: UserRole.values,
              selected: _role,
              labelOf: (r) => r.label,
              onChanged: (r) => setState(() => _role = r),
            ),
            const SizedBox(height: 12),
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
              newPassword: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              validator: Validators.password,
            ),
            const SizedBox(height: 16),
            PrimaryButton(label: 'Create account', loading: loading, onPressed: _submit),
            const SizedBox(height: 20),
            const OrDivider(),
            const SizedBox(height: 20),
            SocialSignInButtons(
              enabled: !loading,
              onPressed: (p) => ref.read(authControllerProvider.notifier).signInWithSocial(p),
            ),
            const SizedBox(height: 8),
            TextLinkButton(
              label: 'Already have an account? Log in',
              onPressed: () => context.go(RouteNames.login),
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
