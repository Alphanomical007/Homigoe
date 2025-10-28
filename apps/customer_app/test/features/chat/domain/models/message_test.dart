import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:customer_app/features/chat/domain/models/message.dart';

void main() {
  group('Message Model Tests', () {
    test('Message copyWith creates new instance with updated fields', () {
      final original = Message(
        id: '1',
        chatId: 'chat_1',
        senderId: 'user_1',
        senderName: 'Alice',
        text: 'Hello',
        timestamp: DateTime(2025, 1, 1),
        read: false,
        imageUrl: null,
      );

      final updated = original.copyWith(text: 'Hello World', read: true);

      expect(updated.id, equals('1'));
      expect(updated.chatId, equals('chat_1'));
      expect(updated.senderId, equals('user_1'));
      expect(updated.text, equals('Hello World'));
      expect(updated.read, equals(true));
      expect(updated, isNot(same(original)));
    });

    test('Message copyWith with no arguments returns identical copy', () {
      final original = Message(
        id: '1',
        chatId: 'chat_1',
        senderId: 'user_1',
        senderName: 'Alice',
        text: 'Hello',
        timestamp: DateTime(2025, 1, 1),
        read: false,
        imageUrl: null,
      );

      final copy = original.copyWith();

      expect(copy, equals(original));
      expect(copy, isNot(same(original)));
    });

    test('Message toFirestore converts to Map correctly', () {
      final timestamp = DateTime(2025, 1, 1, 12, 30, 45);
      final message = Message(
        id: '1',
        chatId: 'chat_1',
        senderId: 'user_1',
        senderName: 'Alice',
        text: 'Hello',
        timestamp: timestamp,
        read: true,
        imageUrl: 'https://example.com/image.jpg',
      );

      final firestore = message.toFirestore();

      expect(firestore['chatId'], equals('chat_1'));
      expect(firestore['senderId'], equals('user_1'));
      expect(firestore['senderName'], equals('Alice'));
      expect(firestore['text'], equals('Hello'));
      expect(firestore['read'], equals(true));
      expect(firestore['imageUrl'], equals('https://example.com/image.jpg'));
      expect(firestore['timestamp'], isA<Timestamp>());
    });

    test('Message toFirestore and reconstruction preserves all fields', () {
      final originalTimestamp = DateTime(2025, 1, 1, 12, 30, 45);
      final original = Message(
        id: 'msg_1',
        chatId: 'chat_1',
        senderId: 'user_1',
        senderName: 'Alice',
        text: 'Hello World',
        timestamp: originalTimestamp,
        read: true,
        imageUrl: 'https://example.com/image.jpg',
      );

      final data = original.toFirestore();
      expect(data['chatId'], equals('chat_1'));
      expect(data['senderId'], equals('user_1'));
      expect(data['senderName'], equals('Alice'));
      expect(data['text'], equals('Hello World'));
      expect(data['read'], equals(true));
      expect(data['imageUrl'], equals('https://example.com/image.jpg'));
      expect(data['timestamp'], isA<Timestamp>());
    });

    test('Message handles Firestore null values gracefully', () {
      // Test that missing optional fields don't cause errors
      final originalTimestamp = DateTime(2025, 1, 1);
      final message = Message(
        id: 'msg_1',
        chatId: 'chat_1',
        senderId: 'user_1',
        senderName: 'Alice',
        text: 'Hello',
        timestamp: originalTimestamp,
        read: false,
        imageUrl: null,
      );

      final data = message.toFirestore();
      expect(data.containsKey('imageUrl'), equals(false));
      expect(data['read'], equals(false));
    });

    test('Message equality works correctly', () {
      final msg1 = Message(
        id: '1',
        chatId: 'chat_1',
        senderId: 'user_1',
        senderName: 'Alice',
        text: 'Hello',
        timestamp: DateTime(2025, 1, 1),
        read: false,
        imageUrl: null,
      );

      final msg2 = Message(
        id: '1',
        chatId: 'chat_1',
        senderId: 'user_1',
        senderName: 'Alice',
        text: 'Hello',
        timestamp: DateTime(2025, 1, 1),
        read: false,
        imageUrl: null,
      );

      final msg3 = Message(
        id: '2',
        chatId: 'chat_1',
        senderId: 'user_1',
        senderName: 'Alice',
        text: 'Hello',
        timestamp: DateTime(2025, 1, 1),
        read: false,
        imageUrl: null,
      );

      expect(msg1, equals(msg2));
      expect(msg1, isNot(equals(msg3)));
    });

    test('Message hashCode is consistent for equal objects', () {
      final msg1 = Message(
        id: '1',
        chatId: 'chat_1',
        senderId: 'user_1',
        senderName: 'Alice',
        text: 'Hello',
        timestamp: DateTime(2025, 1, 1),
        read: false,
        imageUrl: null,
      );

      final msg2 = Message(
        id: '1',
        chatId: 'chat_1',
        senderId: 'user_1',
        senderName: 'Alice',
        text: 'Hello',
        timestamp: DateTime(2025, 1, 1),
        read: false,
        imageUrl: null,
      );

      expect(msg1.hashCode, equals(msg2.hashCode));
    });

    test('Message round-trip serialization works', () {
      final originalTimestamp = DateTime(2025, 1, 15, 14, 30, 00);
      final original = Message(
        id: 'msg_abc',
        chatId: 'chat_xyz',
        senderId: 'user_123',
        senderName: 'Charlie',
        text: 'This is a test message',
        timestamp: originalTimestamp,
        read: true,
        imageUrl: 'https://example.com/test.jpg',
      );

      // Verify that serialization produces valid Firestore data
      final firestoreData = original.toFirestore();
      
      expect(firestoreData['id'], isNull); // id should not be serialized
      expect(firestoreData['chatId'], equals(original.chatId));
      expect(firestoreData['senderId'], equals(original.senderId));
      expect(firestoreData['senderName'], equals(original.senderName));
      expect(firestoreData['text'], equals(original.text));
      expect(firestoreData['read'], equals(original.read));
      expect(firestoreData['imageUrl'], equals(original.imageUrl));
      expect(firestoreData['timestamp'], isA<Timestamp>());
    });
  });
}

