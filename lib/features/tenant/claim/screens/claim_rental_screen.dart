import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/app/theme/theme.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/shared/shared.dart';

class ClaimRentalScreen extends ConsumerStatefulWidget {
  const ClaimRentalScreen({super.key});

  @override
  ConsumerState<ClaimRentalScreen> createState() => _ClaimRentalScreenState();
}

class _ClaimRentalScreenState extends ConsumerState<ClaimRentalScreen> {
  bool _loading = false;
  bool _verificationSent = false;
  bool? _emailVerified;

  Future<void> _sendVerification() async {
    final auth = ref.read(firebaseAuthProvider);
    final user = auth.currentUser;
    if (user == null || user.email == null) {
      context.showError('Sign in with the email your landlord has on file.');
      return;
    }

    setState(() => _loading = true);
    try {
      await user.reload();
      final refreshedUser = auth.currentUser;
      if (refreshedUser == null) {
        throw const AppException('Please sign in again.');
      }
      if (refreshedUser.emailVerified) {
        setState(() => _emailVerified = true);
        await _claimRental();
        return;
      }

      await refreshedUser.sendEmailVerification();
      if (!mounted) return;
      setState(() => _verificationSent = true);
      context.showSuccess(
        'Verification email sent. Check your inbox, then return here.',
      );
    } catch (error) {
      if (mounted) context.showError(ErrorMapper.message(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _claimRental() async {
    final auth = ref.read(firebaseAuthProvider);
    final user = auth.currentUser;
    if (user == null || user.email == null) {
      context.showError('Sign in with the email your landlord has on file.');
      return;
    }

    setState(() => _loading = true);
    try {
      await user.reload();
      final refreshedUser = auth.currentUser;
      if (refreshedUser == null || !refreshedUser.emailVerified) {
        if (mounted) {
          context.showError('Verify your email first, then tap here again.');
        }
        return;
      }
      await refreshedUser.getIdToken(true);

      final profile = ref.read(appUserProvider).valueOrNull;
      if (profile == null || !profile.isTenant) {
        throw const AppException(
          'Sign in with a tenant account to claim a rental.',
        );
      }

      final claimed = await ref
          .read(tenancyRepositoryProvider)
          .claimManualTenant(
            uid: refreshedUser.uid,
            tenantName: profile.name,
            tenantEmail: refreshedUser.email!,
          );
      if (!mounted) return;
      if (claimed) {
        context.showSuccess('Rental linked. Opening your tenant account.');
      } else {
        context.showError(
          'No active rental matches this verified email. Check with your landlord.',
        );
      }
    } catch (error) {
      if (mounted) context.showError(ErrorMapper.message(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(firebaseAuthProvider).currentUser;
    final email = user?.email;
    final isVerified = _emailVerified ?? user?.emailVerified ?? false;

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
      children: [
        Text(
          'Claim rental',
          style: AppTextStyles.screenTitle.copyWith(fontSize: 24),
        ),
        const SizedBox(height: 8),
        Text(
          'Use the same email your landlord entered. Verify it to link your existing rental to this account.',
          style: AppTextStyles.caption.copyWith(fontSize: 14),
        ),
        const SizedBox(height: 20),
        AppCard(
          child: Row(
            children: [
              const Icon(Icons.email_outlined, color: AppColors.ink),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  email ?? 'No email on this account',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              if (isVerified)
                const Icon(Icons.verified_rounded, color: AppColors.success),
            ],
          ),
        ),
        const SizedBox(height: 16),
        PrimaryButton(
          label: isVerified
              ? 'Find my rental'
              : _verificationSent
              ? 'I verified my email'
              : 'Send verification email',
          loading: _loading,
          onPressed: isVerified || _verificationSent
              ? _claimRental
              : _sendVerification,
        ),
        if (_verificationSent && !isVerified) ...[
          const SizedBox(height: 8),
          TextButton(
            onPressed: _loading ? null : _sendVerification,
            child: const Text('Resend verification email'),
          ),
        ],
      ],
    );
  }
}
