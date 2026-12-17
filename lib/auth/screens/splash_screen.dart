import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rentr/app/theme/theme.dart';

/// Splash logo mark and wordmark share this width.
const _splashLogoWidth = 120.0;

/// Shown while the app works out where to go (session and profile loading).
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOut,
                builder: (context, t, child) => Opacity(
                  opacity: t,
                  child: Transform.translate(
                    offset: Offset(0, 8 * (1 - t)),
                    child: child,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset(
                      'assets/images/rentr_logo.svg',
                      width: _splashLogoWidth,
                      height: _splashLogoWidth,
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      width: _splashLogoWidth,
                      child: FittedBox(
                        fit: BoxFit.fitWidth,
                        child: Text(
                          'Rentr',
                          style: AppTextStyles.logo(size: 48),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: SizedBox(
                  width: 88,
                  height: 3,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: const LinearProgressIndicator(
                      minHeight: 3,
                      color: AppColors.ink,
                      backgroundColor: AppColors.line,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
