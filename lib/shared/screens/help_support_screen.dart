import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/providers/providers.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widgets/buttons/secondary_button.dart';
import '../widgets/cards/app_card.dart';
import '../widgets/navigation/section_header.dart';

/// Role-specific FAQ and a way to email support.
class HelpSupportScreen extends ConsumerWidget {
  const HelpSupportScreen({super.key});

  static const _ownerFaq = [
    (
      'How do I add a boarding house?',
      'Open the Home tab and tap + Add. Add photos, details and rules, then save.',
    ),
    (
      'How do I confirm a tenant?',
      'Open the Tenants tab, review the application and tap Approve. Set the rent, '
          'due day and deposit. The tenant gets full access right away.',
    ),
    (
      'How do I record rent?',
      'Rent is paid to you directly. Open the Rent tab, tap the tenant and enter the '
          'amount, method and reference. Rentr does not process payments.',
    ),
    (
      'How does my subscription work?',
      'You pay outside the app, then submit the reference number. Your plan activates '
          'after the payment is checked.',
    ),
  ];

  static const _tenantFaq = [
    (
      'How do I apply for a room?',
      'Open a boarding house, pick a vacant room and tap Apply. The owner reviews your '
          'application.',
    ),
    (
      'When do I get full access?',
      'Rental, payments and requests unlock once an owner confirms you as a tenant.',
    ),
    (
      'How do I pay my rent?',
      'Pay your owner directly (cash, bank transfer or e-wallet). Your owner records it '
          'in Rentr and you can see it under Payments.',
    ),
    (
      'How do I report a problem?',
      'Go to Requests, tap New request, describe the problem and add photos.',
    ),
  ];

  Future<void> _emailSupport(BuildContext context) async {
    final uri = Uri(
      scheme: 'mailto',
      path: AppStrings.supportEmail,
      queryParameters: {'subject': 'Rentr support'},
    );
    var opened = false;
    try {
      opened = await launchUrl(uri);
    } catch (_) {}
    if (!opened && context.mounted) context.showError('Could not open your email app.');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOwner = ref.watch(appUserProvider).valueOrNull?.isOwner ?? false;
    final faq = isOwner ? _ownerFaq : _tenantFaq;

    return Scaffold(
      appBar: AppBar(title: const Text('Help and support')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 32),
        children: [
          const SectionHeader(title: 'Frequently asked'),
          for (final (question, answer) in faq)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                padding: EdgeInsets.zero,
                child: Theme(
                  data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    title: Text(
                      question,
                      style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
                    ),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(answer, style: AppTextStyles.caption.copyWith(fontSize: 13)),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'Still need help?'),
          SecondaryButton(
            label: 'Email support',
            icon: Icons.mail_outline_rounded,
            onPressed: () => _emailSupport(context),
          ),
        ],
      ),
    );
  }
}
