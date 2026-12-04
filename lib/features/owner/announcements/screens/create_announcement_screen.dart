import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/shared/shared.dart';

import '../providers/announcement_providers.dart';

/// Compose an announcement for the selected house.
class CreateAnnouncementScreen extends ConsumerStatefulWidget {
  const CreateAnnouncementScreen({super.key});

  @override
  ConsumerState<CreateAnnouncementScreen> createState() => _CreateAnnouncementScreenState();
}

class _CreateAnnouncementScreenState extends ConsumerState<CreateAnnouncementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _body = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _post() async {
    context.unfocus();
    final house = ref.read(selectedHouseProvider);
    if (house == null || !_formKey.currentState!.validate()) return;

    final ok = await ref.read(announcementControllerProvider.notifier).post(
          houseId: house.id,
          title: _title.text.trim(),
          body: _body.text.trim(),
        );
    if (!mounted || !ok) return;
    context.showSuccess('Announcement posted');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    listenForErrors(context, ref, announcementControllerProvider);
    final loading = ref.watch(announcementControllerProvider).isLoading;
    final house = ref.watch(selectedHouseProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('New announcement')),
      body: house == null
          ? const EmptyState(title: 'No boarding house yet')
          : SafeArea(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(22, 8, 22, 32),
                  children: [
                    Text('Posting to ${house.name}', style: AppTextStyles.caption),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _title,
                      label: 'Title',
                      hint: 'e.g. Water interruption on Sunday',
                      textCapitalization: TextCapitalization.sentences,
                      validator: (v) => Validators.required(v, 'Title'),
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      controller: _body,
                      label: 'Message',
                      minLines: 4,
                      maxLines: 8,
                      textCapitalization: TextCapitalization.sentences,
                      validator: (v) => Validators.required(v, 'Message'),
                    ),
                    const SizedBox(height: 24),
                    PrimaryButton(label: 'Post announcement', loading: loading, onPressed: _post),
                  ],
                ),
              ),
            ),
    );
  }
}
