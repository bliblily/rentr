import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('bundled SVGs render', (tester) async {
    for (final path in [
      'assets/images/rentr_logo.svg',
      'assets/icons/google.svg',
      'assets/icons/apple.svg',
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: Center(child: SvgPicture.asset(path))),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$path threw');
      // ignore: avoid_print
      print('rendered $path');
    }
  });
}
