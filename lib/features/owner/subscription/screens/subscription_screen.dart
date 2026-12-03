import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rentr/app/router/route_names.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/shared/shared.dart';
import 'package:rentr/app/theme/theme.dart';
import '../providers/subscription_controller.dart';
import '../widgets/plan_card.dart';
import '../widgets/subscription_status_banner.dart';

/// Shown to owners without an active plan: choose a plan and confirm to
/// activate it. Payment is settled with Rentr outside the app.
class OwnerSubscriptionScreen extends ConsumerWidget {
  const OwnerSubscriptionScreen({super.key});

  Future<void> _subscribe(BuildContext context, WidgetRef ref, SubscriptionPlan plan) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Subscribe to ${plan.name}?',
      message: '${plan.pricePerMonth.peso} per month for '
          '${plan.houseLimitLabel.toLowerCase()}. Your plan activates immediately; '
          'please settle the payment with Rentr.',
      confirmLabel: 'Subscribe',
    );
    if (!confirmed || !context.mounted) return;

    final ok = await ref.read(subscriptionControllerProvider.notifier).subscribe(plan);
    if (!context.mounted || !ok) return;
    context.showSuccess('You are now subscribed to ${plan.name}.');
    if (context.canPop()) context.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    listenForErrors(context, ref, subscriptionControllerProvider);
    final subscription = ref.watch(subscriptionProvider).valueOrNull;
    final loading = ref.watch(subscriptionControllerProvider).isLoading;

    return Scaffold(
      appBar: RentrAppBar(
        showAccountMenu: false,
        actions: [
          IconButton(
            tooltip: 'Close',
            icon: const Icon(Icons.close_rounded),
            onPressed: () {
              ref.read(paywallDismissedProvider.notifier).state = true;
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(RouteNames.ownerHome);
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
        children: [
          Text('Choose a plan', style: AppTextStyles.screenTitle.copyWith(fontSize: 24)),
          const SizedBox(height: 4),
          Text(
            'Owners subscribe to manage their boarding houses. Tenants always use Rentr free.',
            style: AppTextStyles.caption,
          ),
          const SizedBox(height: 16),
          if (subscription != null) SubscriptionStatusBanner(subscription: subscription),
          for (final plan in SubscriptionPlan.all) ...[
            PlanCard(
              plan: plan,
              enabled: !loading,
              onChoose: () => _subscribe(context, ref, plan),
            ),
            const SizedBox(height: 12),
          ],
          const AppCard(
            color: AppColors.neutralBg,
            child: Text(
              'Your plan activates as soon as you confirm. Payment is settled directly '
              'with Rentr outside the app.',
            ),
          ),
        ],
      ),
    );
  }
}
