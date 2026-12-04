import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/shared/shared.dart';

import '../providers/request_providers.dart';

/// New maintenance request with an optional description and photos.
class SubmitRequestScreen extends ConsumerStatefulWidget {
  const SubmitRequestScreen({super.key});

  @override
  ConsumerState<SubmitRequestScreen> createState() => _SubmitRequestScreenState();
}

class _SubmitRequestScreenState extends ConsumerState<SubmitRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  List<PhotoItem> _photos = [];

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    context.unfocus();
    if (!_formKey.currentState!.validate()) return;

    final ok = await ref.read(requestControllerProvider.notifier).submit(RequestDraft(
          title: _title.text.trim(),
          description: _description.text.trim(),
          photos: _photos,
        ));
    if (!mounted || !ok) return;
    context.showSuccess('Request sent to your owner');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    listenForErrors(context, ref, requestControllerProvider);
    final loading = ref.watch(requestControllerProvider).isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('New request')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 32),
            children: [
              AppTextField(
                controller: _title,
                label: 'What needs fixing?',
                hint: 'e.g. Leaking faucet',
                textCapitalization: TextCapitalization.sentences,
                validator: (v) => Validators.required(v, 'Title'),
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: _description,
                label: 'Details (optional)',
                hint: 'Where is it, since when?',
                minLines: 3,
                maxLines: 6,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 20),
              const SectionHeader(title: 'Photos'),
              Text(
                'Up to ${ImageUtils.maxRequestPhotos} photos help the owner see the problem.',
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: 12),
              PhotoPickerGrid(
                items: _photos,
                maxPhotos: ImageUtils.maxRequestPhotos,
                onChanged: (v) => setState(() => _photos = v),
              ),
              const SizedBox(height: 24),
              PrimaryButton(label: 'Send request', loading: loading, onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}
