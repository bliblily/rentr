import 'package:flutter/material.dart';
import 'package:rentr/app/theme/theme.dart';

/// Shown while the app works out where to go (session and profile loading).
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOut,
          builder: (context, t, child) => Opacity(
            opacity: t,
            child: Transform.translate(offset: Offset(0, 8 * (1 - t)), child: child),
          ),
          child: Text('Rentr', style: AppTextStyles.logo(size: 54)),
        ),
      ),
    );
  }
}
