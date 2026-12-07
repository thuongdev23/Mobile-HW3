import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:realtime_messenger/main.dart';

void main() {
  test('room validation rejects paths and accepts shared codes', () {
    expect(validateRoom('hello-123'), isNull);
    expect(validateRoom('TeamABC'), isNull);
    for (final room in ['', 'ab', '../rooms', 'a/b', 'with space']) {
      expect(validateRoom(room), isNotNull);
    }
    expect(validateRoom('a' * 41), isNotNull);
    expect(validateName('  '), isNotNull);
    expect(validateName('Alice'), isNull);
    expect(validateName('a' * 31), isNotNull);
  });

  testWidgets(
    'join form prevents empty credentials before accessing Firebase',
    (tester) async {
      await tester.pumpWidget(const MessengerApp());
      await tester.tap(find.text('Join chat'));
      await tester.pump();
      expect(find.text('Enter a name (1–30 characters).'), findsOneWidget);
      expect(
        find.text('Use 3–40 letters, numbers, or hyphens.'),
        findsOneWidget,
      );
      expect(find.text('Start a conversation'), findsOneWidget);
    },
  );

  testWidgets('unconfigured app gives a setup message', (tester) async {
    await tester.pumpWidget(
      const MessengerApp(startupError: 'Configure Firebase first.'),
    );
    expect(find.text('Configure Firebase first.'), findsOneWidget);
    expect(find.text('Join chat'), findsNothing);
  });

  testWidgets('pending messages are distinct from confirmed messages', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: MessageBubble(
            text: 'Hello Bob',
            name: 'Alice',
            mine: true,
            time: null,
            pending: true,
          ),
        ),
      ),
    );
    expect(find.text('Hello Bob'), findsOneWidget);
    expect(find.text('Alice (you)'), findsOneWidget);
    expect(find.text('Sending…'), findsOneWidget);
  });
}
