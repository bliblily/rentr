import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/shared/shared.dart';

import '../../inquiries/widgets/my_inquiries_section.dart';
import '../providers/application_providers.dart';
import '../widgets/application_status_tile.dart';

class MyApplicationsScreen extends ConsumerWidget {
  const MyApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final apps = ref.watch(myApplicationsProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
      children: [
        Text('My applications', style: AppTextStyles.screenTitle),
        const SizedBox(height: 4),
        Text(
          'The owner reviews each application. You get full access once you are '
          'confirmed as a tenant.',
          style: AppTextStyles.caption,
        ),
        const SizedBox(height: 16),
        apps.when(
          loading: () => const Padding(padding: EdgeInsets.all(24), child: LoadingView()),
          error: (e, _) => ErrorView(error: e),
          data: (list) => list.isEmpty
              ? const EmptyState(
                  title: 'No applications yet',
                  message: 'Browse boarding houses and apply for a room.',
                  icon: Icons.assignment_outlined,
                )
              : Column(
                  children: [
                    for (final a in list)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: ApplicationStatusTile(application: a),
                      ),
                  ],
                ),
        ),
        const MyInquiriesSection(),
      ],
    );
  }
}