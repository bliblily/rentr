import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/router/route_names.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/models/models.dart';
import 'package:rentr/shared/shared.dart';

import '../providers/request_providers.dart';

/// Tenant Requests tab: my maintenance requests and their status.
class MyRequestsScreen extends ConsumerWidget {
  const MyRequestsScreen({super.key});

  void _showDetails(BuildContext context, MaintenanceRequest r) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusXl)),
      ),
      builder: (_) => _RequestSheet(request: r),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requests = ref.watch(myRequestsProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(RouteNames.tenantRequestNew),
        backgroundColor: AppColors.ink,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New request'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 96),
        children: [
          Text('Requests', style: AppTextStyles.screenTitle.copyWith(fontSize: 24)),
          const SizedBox(height: 4),
          Text('Report a problem in your room or the house.', style: AppTextStyles.caption),
          const SizedBox(height: 16),
          requests.when(
            loading: () => const Padding(padding: EdgeInsets.all(24), child: LoadingView()),
            error: (e, _) => ErrorView(error: e),
            data: (list) => list.isEmpty
                ? const EmptyState(
                    title: 'No requests yet',
                    message: 'Tap New request if something needs fixing.',
                    icon: Icons.build_outlined,
                  )
                : Column(
                    children: [
                      for (final r in list)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: InfoListTile(
                            title: r.title,
                            subtitle: r.createdAt == null
                                ? r.roomLabel
                                : '${r.roomLabel} · ${r.createdAt!.shortDate}',
                            leadingIcon: Icons.build_outlined,
                            trailing: StatusBadge.request(r.status),
                            onTap: () => _showDetails(context, r),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _RequestSheet extends StatelessWidget {
  const _RequestSheet({required this.request});

  final MaintenanceRequest request;

  @override
  Widget build(BuildContext context) {
    final r = request;
    final note = r.ownerNote;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(r.title, style: AppTextStyles.screenTitle.copyWith(fontSize: 18)),
                ),
                StatusBadge.request(r.status),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              r.createdAt == null
                  ? r.roomLabel
                  : '${r.roomLabel} · Sent ${r.createdAt!.shortDate}',
              style: AppTextStyles.caption,
            ),
            if (r.description.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(r.description),
            ],
            if (r.photoUrls.isNotEmpty) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                child: ImageCarousel(urls: r.photoUrls, height: 200),
              ),
            ],
            if (note != null && note.isNotEmpty) ...[
              const SizedBox(height: 12),
              AppCard(
                color: AppColors.neutralBg,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Note from your owner', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(note),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
