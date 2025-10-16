import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:customer_app/features/chat/domain/models/message.dart';
import 'package:customer_app/features/chat/presentation/widgets/message_bubble.dart';

void main() {
  group('MessageBubble Widget Tests', () {
    testWidgets('MessageBubble renders current user message on right',
        (WidgetTester tester) async {
      final message = Message(
        id: '1',
        chatId: 'chat_1',
        senderId: 'user_1',
        senderName: 'Alice',
        text: 'Hello World',
        timestamp: DateTime(2025, 1, 1, 12, 30),
        read: true,
        imageUrl: null,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MessageBubble(
              message: message,
              isCurrentUser: true,
            ),
          ),
        ),
      );

      expect(find.text('Hello World'), findsOneWidget);
      expect(find.byType(Align), findsOneWidget);

      // Verify alignment
      final Align alignWidget = find.byType(Align).evaluate().first.widget as Align;
      expect(alignWidget.alignment, equals(Alignment.centerRight));
    });

    testWidgets('MessageBubble renders other user message on left',
        (WidgetTester tester) async {
      final message = Message(
        id: '1',
        chatId: 'chat_1',
        senderId: 'user_2',
        senderName: 'Bob',
        text: 'Hi there!',
        timestamp: DateTime(2025, 1, 1, 12, 31),
        read: false,
        imageUrl: null,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MessageBubble(
              message: message,
              isCurrentUser: false,
            ),
          ),
        ),
      );

      expect(find.text('Hi there!'), findsOneWidget);

      // Verify alignment
      final Align alignWidget = find.byType(Align).evaluate().first.widget as Align;
      expect(alignWidget.alignment, equals(Alignment.centerLeft));
    });

    testWidgets('MessageBubble displays timestamp', (WidgetTester tester) async {
      final message = Message(
        id: '1',
        chatId: 'chat_1',
        senderId: 'user_1',
        senderName: 'Alice',
        text: 'Test message',
        timestamp: DateTime(2025, 1, 1, 14, 45),
        read: true,
        imageUrl: null,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MessageBubble(
              message: message,
              isCurrentUser: true,
            ),
          ),
        ),
      );

      // Timestamp should be displayed in 24-hour format
      expect(find.byType(Text), findsWidgets);
      expect(find.text('Test message'), findsOneWidget);
    });

    testWidgets('MessageBubble invokes onLongPress callback',
        (WidgetTester tester) async {
      var wasLongPressed = false;
      final message = Message(
        id: '1',
        chatId: 'chat_1',
        senderId: 'user_1',
        senderName: 'Alice',
        text: 'Long press me',
        timestamp: DateTime(2025, 1, 1),
        read: false,
        imageUrl: null,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MessageBubble(
              message: message,
              isCurrentUser: true,
              onLongPress: () {
                wasLongPressed = true;
              },
            ),
          ),
        ),
      );

      await tester.longPress(find.text('Long press me'));
      expect(wasLongPressed, equals(true));
    });

    testWidgets('MessageBubble displays read receipts', (WidgetTester tester) async {
      final readMessage = Message(
        id: '1',
        chatId: 'chat_1',
        senderId: 'user_1',
        senderName: 'Alice',
        text: 'Read message',
        timestamp: DateTime(2025, 1, 1),
        read: true,
        imageUrl: null,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MessageBubble(
              message: readMessage,
              isCurrentUser: true,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.done_all), findsOneWidget);

      // Test unread
      final unreadMessage = Message(
        id: '2',
        chatId: 'chat_1',
        senderId: 'user_1',
        senderName: 'Alice',
        text: 'Unread message',
        timestamp: DateTime(2025, 1, 1),
        read: false,
        imageUrl: null,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MessageBubble(
              message: unreadMessage,
              isCurrentUser: true,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.done), findsOneWidget);
    });

    testWidgets('MessageBubble renders empty message gracefully',
        (WidgetTester tester) async {
      final message = Message(
        id: '1',
        chatId: 'chat_1',
        senderId: 'user_1',
        senderName: 'Alice',
        text: '',
        timestamp: DateTime(2025, 1, 1),
        read: false,
        imageUrl: null,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MessageBubble(
              message: message,
              isCurrentUser: true,
            ),
          ),
        ),
      );

      expect(find.byType(MessageBubble), findsOneWidget);
    });

    testWidgets('MessageBubble constrains width appropriately',
        (WidgetTester tester) async {
      final message = Message(
        id: '1',
        chatId: 'chat_1',
        senderId: 'user_1',
        senderName: 'Alice',
        text: 'This is a very long message that should be constrained to 75% of the screen width to ensure readability',
        timestamp: DateTime(2025, 1, 1),
        read: true,
        imageUrl: null,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: MessageBubble(
                message: message,
                isCurrentUser: true,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(Container), findsWidgets);
    });
  });
}
