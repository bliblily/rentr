import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rentr/core/core.dart';

import '../controllers/social_sign_in_service.dart';

/// "Continue with Google" (and Apple on iOS). Facebook is not set up yet.
class SocialSignInButtons extends StatelessWidget {
  const SocialSignInButtons({super.key, required this.onPressed, this.enabled = true});

  final ValueChanged<SocialProvider> onPressed;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SocialButton(
          label: 'Continue with Google',
          iconAsset: AppAssets.googleIcon,
          onPressed: enabled ? () => onPressed(SocialProvider.google) : null,
        ),
        if (SocialSignInService.appleAvailable) ...[
          const SizedBox(height: 10),
          _SocialButton(
            label: 'Continue with Apple',
            iconAsset: AppAssets.appleIcon,
            onPressed: enabled ? () => onPressed(SocialProvider.apple) : null,
          ),
        ],
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({required this.label, required this.iconAsset, required this.onPressed});

  final String label;
  final String iconAsset;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(iconAsset, width: 20, height: 20),
          const SizedBox(width: 10),
          Text(label),
        ],
      ),
    );
  }
}
