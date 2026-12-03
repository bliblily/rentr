import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/shared/shared.dart';

import '../providers/tenant_providers.dart';
import '../widgets/application_card.dart';

/// Pending applications of one house (shown inside the Tenants tab).
class OwnerApplicationsView extends ConsumerWidget {
  const OwnerApplicationsView({super.key, required this.houseId});

  final String houseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref.watch(pendingApplicationsProvider(houseId)).when(
          loading: () => const Padding(padding: EdgeInsets.all(24), child: LoadingView()),
          error: (e, _) => ErrorView(error: e),
          data: (list) => list.isEmpty
              ? const EmptyState(
                  title: 'No pending applications',
                  message: 'Applications from tenants will show up here.',
                  icon: Icons.assignment_outlined,
                )
              : Column(
                  children: [
                    for (final a in list)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: ApplicationCard(application: a),
                      ),
                  ],
                ),
        );
  }
}