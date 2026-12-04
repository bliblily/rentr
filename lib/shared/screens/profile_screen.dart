import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/providers/providers.dart';

import '../widgets/buttons/primary_button.dart';
import '../widgets/feedback/loading_view.dart';
import '../widgets/feedback/status_badge.dart';
import '../widgets/inputs/app_text_field.dart';
import '../widgets/navigation/avatar_menu_button.dart';

/// Edit name, phone and photo. Email and account type are read-only.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: ref.read(appUserProvider).valueOrNull?.name);
  late final _phone = TextEditingController(text: ref.read(appUserProvider).valueOrNull?.phone);
  XFile? _photo;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final file = await ref.read(imagePickerServiceProvider).pickOne();
      if (file != null) setState(() => _photo = file);
    } catch (_) {
      if (mounted) context.showError('Could not open your photos.');
    }
  }

  Future<void> _save() async {
    context.unfocus();
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref.read(profileControllerProvider.notifier).save(
          name: _name.text.trim(),
          phone: _phone.text.trim(),
          newPhoto: _photo,
        );
    if (!mounted || !ok) return;
    context.showSuccess('Profile updated');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    listenForErrors(context, ref, profileControllerProvider);
    final user = ref.watch(appUserProvider).valueOrNull;
    final loading = ref.watch(profileControllerProvider).isLoading;
    if (user == null) return const Scaffold(body: LoadingView());

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 32),
            children: [
              Center(
                child: Stack(
                  children: [
                    _photo != null
                        ? CircleAvatar(
                            radius: 48,
                            backgroundImage: FileImage(File(_photo!.path)),
                          )
                        : UserAvatar(name: user.name, photoUrl: user.photoUrl, radius: 48),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Material(
                        color: AppColors.ink,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: _pickPhoto,
                          child: const SizedBox(
                            width: 36,
                            height: 36,
                            child: Icon(Icons.photo_camera_outlined, color: Colors.white, size: 18),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              AppTextField(
                controller: _name,
                label: 'Full name',
                textCapitalization: TextCapitalization.words,
                validator: (v) => Validators.required(v, 'Name'),
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: _phone,
                label: 'Phone number (optional)',
                keyboardType: TextInputType.phone,
                validator: Validators.phone,
              ),
              const SizedBox(height: 14),
              AppTextField(label: 'Email', initialValue: user.email, enabled: false),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Account type', style: AppTextStyles.caption),
                  StatusBadge(user.role.label),
                ],
              ),
              const SizedBox(height: 24),
              PrimaryButton(label: 'Save changes', loading: loading, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
