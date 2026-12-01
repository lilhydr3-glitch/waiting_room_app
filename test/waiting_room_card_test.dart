import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waiting_room_app/waiting_room_card.dart';

void main() {
  testWidgets('WaitingRoomCard displays the name correctly',
      (WidgetTester tester) async {
    // Build our widget.
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: WaitingRoomCard(name: 'Alice'),
        ),
      ),
    );

    // Verify that the widget renders the correct name.
    expect(find.text('Hello,'), findsOneWidget);
    expect(find.text('Alice'), findsOneWidget);
    expect(find.textContaining('Current Time:'), findsOneWidget);

    // Dispose the tree so the periodic timer is cancelled before the test ends.
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
