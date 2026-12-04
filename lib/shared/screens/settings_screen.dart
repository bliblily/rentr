import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/providers/providers.dart';

import '../widgets/cards/app_card.dart';
import '../widgets/feedback/error_view.dart';
import '../widgets/feedback/loading_view.dart';
import '../widgets/feedback/status_badge.dart';
import '../widgets/navigation/section_header.dart';

/// Notification preferences, subscription info (owners) and app version.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(notificationPrefsProvider);
    final notifier = ref.read(notificationPrefsProvider.notifier);
    final isOwner = ref.watch(appUserProvider).valueOrNull?.isOwner ?? false;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 32),
        children: [
          const SectionHeader(title: 'Notifications'),
          prefs.when(
            loading: () => const Padding(padding: EdgeInsets.all(24), child: LoadingView()),
            error: (e, _) => ErrorView(error: e),
            data: (p) => Column(
              children: [
                _SwitchTile(
                  title: 'Push notifications',
                  subtitle: 'Allow alerts on this device',
                  value: p.push,
                  onChanged: (v) => notifier.save(p.copyWith(push: v)),
                ),
                _SwitchTile(
                  title: isOwner ? 'Overdue rent alerts' : 'Rent due reminders',
                  subtitle: 'Before and after due dates',
                  value: p.rent,
                  onChanged: (v) => notifier.save(p.copyWith(rent: v)),
                ),
                _SwitchTile(
                  title: isOwner
                      ? 'Applications, requests and inquiries'
                      : 'Announcements and updates',
                  subtitle: isOwner ? 'When tenants write to you' : 'News and request updates',
                  value: p.news,
                  onChanged: (v) => notifier.save(p.copyWith(news: v)),
                ),
              ],
            ),
          ),
          Text(
            'These choices are saved on this device. Push delivery is not switched on yet.',
            style: AppTextStyles.caption,
          ),
          if (isOwner) ...[
            const SizedBox(height: 24),
            const SectionHeader(title: 'Subscription'),
            const _SubscriptionCard(),
          ],
          const SizedBox(height: 24),
          const SectionHeader(title: 'About'),
          AppCard(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Version', style: AppTextStyles.caption),
                const Text(AppStrings.appVersion),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: SwitchListTile.adaptive(
          value: value,
          onChanged: onChanged,
          title: Text(title),
          subtitle: Text(subtitle, style: AppTextStyles.caption),
        ),
      ),
    );
  }
}

class _SubscriptionCard extends ConsumerWidget {
  const _SubscriptionCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sub = ref.watch(subscriptionProvider).valueOrNull;
    if (sub == null) return const SizedBox.shrink();
    final plan = sub.plan;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                plan == null ? 'No plan' : '${plan.name} plan',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              StatusBadge.subscription(sub.status),
            ],
          ),
          if (plan != null) ...[
            const SizedBox(height: 4),
            Text(
              '${plan.houseLimitLabel} · ${plan.pricePerMonth.peso}/mo',
              style: AppTextStyles.caption,
            ),
          ],
          if (sub.validUntil != null)
            Text('Valid until ${sub.validUntil!.shortDate}', style: AppTextStyles.caption),
        ],
      ),
    );
  }
}
