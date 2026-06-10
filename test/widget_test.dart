import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:thematic_events/main.dart';

void main() {
  testWidgets('Thematic Events app launches smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ThematicEventsApp());

    // Verify the app renders without crashing.
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}