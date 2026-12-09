import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rentr/app/router/route_names.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/providers/providers.dart';

import 'router/app_router.dart';
import 'theme/app_theme.dart';

class RentrApp extends ConsumerWidget {
  const RentrApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(appUserProvider).valueOrNull;
    if (user != null) {
      unawaited(NotificationService.registerUser(user.uid));
    }
    NotificationService.setOpenHandler(
      () => ref.read(routerProvider).push(RouteNames.notifications),
    );

    return MaterialApp.router(
      title: 'Rentr',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      themeMode: ThemeMode.light,
      scaffoldMessengerKey: rootScaffoldMessengerKey,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
