import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rentr/shared/widgets/house/house_image_card.dart';

void main() {
  testWidgets('bookmark starts outlined and calls the save callback', (
    tester,
  ) async {
    var tapped = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HouseImageCard(
            title: 'Sunrise Boarding House',
            address: 'Davao City',
            showBookmark: true,
            onBookmarkPressed: () => tapped++,
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.bookmark_border_rounded), findsOneWidget);
    expect(find.byTooltip('Save house'), findsOneWidget);

    await tester.tap(find.byTooltip('Save house'));
    expect(tapped, 1);
  });

  testWidgets('saved house shows a filled bookmark', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: HouseImageCard(
            title: 'Sunrise Boarding House',
            address: 'Davao City',
            showBookmark: true,
            isSaved: true,
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.bookmark_rounded), findsOneWidget);
    expect(find.byTooltip('Remove saved house'), findsOneWidget);
  });
}
