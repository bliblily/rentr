import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/shared/shared.dart';

import '../providers/maintenance_providers.dart';

class OwnerMaintenanceDetailScreen extends ConsumerWidget {
  const OwnerMaintenanceDetailScreen({super.key, required this.requestId});

  final String requestId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref.watch(requestByIdProvider(requestId)).when(
          loading: () => const Scaffold(body: LoadingView()),
          error: (e, _) => Scaffold(appBar: AppBar(), body: ErrorView(error: e)),
          data: (request) => request == null
              ? Scaffold(appBar: AppBar(), body: const EmptyState(title: 'Request not found'))
              : _Body(request: request),
        );
  }
}

class _Body extends ConsumerStatefulWidget {
  const _Body({required this.request});

  final MaintenanceRequest request;

  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState extends ConsumerState<_Body> {
  late RequestStatus _status = widget.request.status;
  late final _note = TextEditingController(text: widget.request.ownerNote);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    context.unfocus();
    final ok = await ref.read(maintenanceControllerProvider.notifier).updateStatus(
          widget.request.id,
          _status,
          ownerNote: _note.text.trim(),
        );
    if (!mounted || !ok) return;
    context.showSuccess('Request updated');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    listenForErrors(context, ref, maintenanceControllerProvider);
    final loading = ref.watch(maintenanceControllerProvider).isLoading;
    final r = widget.request;
    final created = r.createdAt;

    return Scaffold(
      appBar: AppBar(title: const Text('Request')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 32),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(r.title, style: AppTextStyles.screenTitle.copyWith(fontSize: 20)),
                ),
                StatusBadge.request(r.status),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              [
                r.roomLabel,
                r.tenantName,
                if (created != null) 'Sent ${created.shortDate}',
              ].join(' · '),
              style: AppTextStyles.caption,
            ),
            if (r.description.isNotEmpty) ...[
              const SizedBox(height: 16),
              AppCard(child: Text(r.description)),
            ],
            if (r.photoUrls.isNotEmpty) ...[
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                child: ImageCarousel(urls: r.photoUrls, height: 220),
              ),
            ],
            const SizedBox(height: 24),
            const SectionHeader(title: 'Update status'),
            SegmentedToggle<RequestStatus>(
              options: RequestStatus.values,
              selected: _status,
              labelOf: (s) => s.label,
              onChanged: (s) => setState(() => _status = s),
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _note,
              label: 'Note to tenant (optional)',
              hint: 'e.g. The plumber comes on Friday',
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 20),
            PrimaryButton(label: 'Save update', loading: loading, onPressed: _save),
          ],
        ),
      ),
    );
  }
}
