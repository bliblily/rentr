import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rentr/core/core.dart';
import 'package:rentr/providers/providers.dart';
import 'package:rentr/shared/screens/notifications_screen.dart';

void main() {
  testWidgets('notifications screen renders an empty inbox', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserIdProvider.overrideWithValue('user-1'),
          myNotificationsProvider.overrideWith((ref) => Stream.value(const [])),
          notificationPrefsProvider.overrideWith(() => _FakePrefsNotifier()),
        ],
        child: const MaterialApp(home: NotificationsScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('You’re all caught up'), findsOneWidget);
  });
}

class _FakePrefsNotifier extends NotificationPrefsNotifier {
  @override
  Future<NotificationPrefs> build() async =>
      const NotificationPrefs(push: false, rent: true, news: true);
}
