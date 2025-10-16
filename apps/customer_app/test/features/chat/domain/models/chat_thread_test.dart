import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:customer_app/features/chat/domain/models/chat_thread.dart';

void main() {
  group('ChatThread Model Tests', () {
    test('ChatThread copyWith creates new instance with updated fields', () {
      final original = ChatThread(
        id: 'thread_1',
        userId: 'user_1',
        providerId: 'provider_1',
        serviceId: 'service_1',
        serviceName: 'Plumbing',
        lastMessage: 'Hello!',
        lastMessageTime: DateTime(2025, 1, 1),
        unreadCount: 5,
        providerName: 'John',
        providerImageUrl: 'https://example.com/john.jpg',
      );

      final updated = original.copyWith(
        unreadCount: 0,
        lastMessage: 'Goodbye!',
      );

      expect(updated.id, equals('thread_1'));
      expect(updated.unreadCount, equals(0));
      expect(updated.lastMessage, equals('Goodbye!'));
      expect(updated.providerId, equals('provider_1'));
      expect(updated, isNot(same(original)));
    });

    test('ChatThread copyWith with no arguments returns identical copy', () {
      final original = ChatThread(
        id: 'thread_1',
        userId: 'user_1',
        providerId: 'provider_1',
        serviceId: 'service_1',
        serviceName: 'Plumbing',
        lastMessage: 'Hello!',
        lastMessageTime: DateTime(2025, 1, 1),
        unreadCount: 3,
        providerName: 'John',
        providerImageUrl: 'https://example.com/john.jpg',
      );

      final copy = original.copyWith();

      expect(copy, equals(original));
      expect(copy, isNot(same(original)));
    });

    test('ChatThread toFirestore converts to Map correctly', () {
      final timestamp = DateTime(2025, 1, 1, 12, 30, 45);
      final thread = ChatThread(
        id: 'thread_1',
        userId: 'user_1',
        providerId: 'provider_1',
        serviceId: 'service_1',
        serviceName: 'Plumbing',
        lastMessage: 'Looking forward to it!',
        lastMessageTime: timestamp,
        unreadCount: 2,
        providerName: 'John Doe',
        providerImageUrl: 'https://example.com/john.jpg',
      );

      final firestore = thread.toFirestore();

      expect(firestore['userId'], equals('user_1'));
      expect(firestore['providerId'], equals('provider_1'));
      expect(firestore['serviceId'], equals('service_1'));
      expect(firestore['serviceName'], equals('Plumbing'));
      expect(firestore['lastMessage'], equals('Looking forward to it!'));
      expect(firestore['unreadCount'], equals(2));
      expect(firestore['providerName'], equals('John Doe'));
      expect(firestore['providerImageUrl'], equals('https://example.com/john.jpg'));
      expect(firestore['lastMessageTime'], isA<Timestamp>());
    });

    test('ChatThread handles null optional fields', () {
      final timestamp = DateTime(2025, 1, 1);
      final thread = ChatThread(
        id: 'thread_1',
        userId: 'user_1',
        providerId: 'provider_1',
        serviceId: 'service_1',
        serviceName: 'Service',
        lastMessage: 'Hello',
        lastMessageTime: timestamp,
        unreadCount: 0,
        providerName: 'Provider',
        providerImageUrl: null,
      );

      final data = thread.toFirestore();
      expect(data.containsKey('providerImageUrl'), equals(false));
    });

    test('ChatThread equality works correctly', () {
      final thread1 = ChatThread(
        id: 'thread_1',
        userId: 'user_1',
        providerId: 'provider_1',
        serviceId: 'service_1',
        serviceName: 'Plumbing',
        lastMessage: 'Hello!',
        lastMessageTime: DateTime(2025, 1, 1),
        unreadCount: 5,
        providerName: 'John',
        providerImageUrl: 'https://example.com/john.jpg',
      );

      final thread2 = ChatThread(
        id: 'thread_1',
        userId: 'user_1',
        providerId: 'provider_1',
        serviceId: 'service_1',
        serviceName: 'Plumbing',
        lastMessage: 'Hello!',
        lastMessageTime: DateTime(2025, 1, 1),
        unreadCount: 5,
        providerName: 'John',
        providerImageUrl: 'https://example.com/john.jpg',
      );

      final thread3 = ChatThread(
        id: 'thread_2',
        userId: 'user_1',
        providerId: 'provider_1',
        serviceId: 'service_1',
        serviceName: 'Plumbing',
        lastMessage: 'Hello!',
        lastMessageTime: DateTime(2025, 1, 1),
        unreadCount: 5,
        providerName: 'John',
        providerImageUrl: 'https://example.com/john.jpg',
      );

      expect(thread1, equals(thread2));
      expect(thread1, isNot(equals(thread3)));
    });

    test('ChatThread hashCode is consistent for equal objects', () {
      final thread1 = ChatThread(
        id: 'thread_1',
        userId: 'user_1',
        providerId: 'provider_1',
        serviceId: 'service_1',
        serviceName: 'Plumbing',
        lastMessage: 'Hello!',
        lastMessageTime: DateTime(2025, 1, 1),
        unreadCount: 5,
        providerName: 'John',
        providerImageUrl: 'https://example.com/john.jpg',
      );

      final thread2 = ChatThread(
        id: 'thread_1',
        userId: 'user_1',
        providerId: 'provider_1',
        serviceId: 'service_1',
        serviceName: 'Plumbing',
        lastMessage: 'Hello!',
        lastMessageTime: DateTime(2025, 1, 1),
        unreadCount: 5,
        providerName: 'John',
        providerImageUrl: 'https://example.com/john.jpg',
      );

      expect(thread1.hashCode, equals(thread2.hashCode));
    });

    test('ChatThread serialization produces valid Firestore data', () {
      final originalTimestamp = DateTime(2025, 1, 15, 14, 30, 00);
      final original = ChatThread(
        id: 'thread_xyz',
        userId: 'user_abc',
        providerId: 'provider_123',
        serviceId: 'service_xyz',
        serviceName: 'Electrical Work',
        lastMessage: 'Thanks for the help!',
        lastMessageTime: originalTimestamp,
        unreadCount: 1,
        providerName: 'Alice Smith',
        providerImageUrl: 'https://example.com/alice.jpg',
      );

      final data = original.toFirestore();

      expect(data['id'], isNull); // id not serialized
      expect(data['userId'], equals(original.userId));
      expect(data['providerId'], equals(original.providerId));
      expect(data['serviceId'], equals(original.serviceId));
      expect(data['serviceName'], equals(original.serviceName));
      expect(data['lastMessage'], equals(original.lastMessage));
      expect(data['unreadCount'], equals(original.unreadCount));
      expect(data['providerName'], equals(original.providerName));
      expect(data['providerImageUrl'], equals(original.providerImageUrl));
      expect(data['lastMessageTime'], isA<Timestamp>());
    });

    test('ChatThread correctly tracks unread messages', () {
      final thread = ChatThread(
        id: 'thread_1',
        userId: 'user_1',
        providerId: 'provider_1',
        serviceId: 'service_1',
        serviceName: 'Plumbing',
        lastMessage: 'New message',
        lastMessageTime: DateTime.now(),
        unreadCount: 3,
        providerName: 'John',
        providerImageUrl: null,
      );

      expect(thread.unreadCount, equals(3));

      final updated = thread.copyWith(unreadCount: 0);
      expect(updated.unreadCount, equals(0));
      expect(thread.unreadCount, equals(3)); // Original unchanged
    });

    test('ChatThread handles multiple provider info fields', () {
      final thread = ChatThread(
        id: 'thread_1',
        userId: 'user_1',
        providerId: 'provider_1',
        serviceId: 'service_1',
        serviceName: 'Complex Service Name',
        lastMessage: 'Very long last message that might be truncated in UI but should be stored completely',
        lastMessageTime: DateTime(2025, 1, 1),
        unreadCount: 0,
        providerName: 'Provider With Long Name',
        providerImageUrl: 'https://example.com/path/to/very/long/image/url.jpg',
      );

      expect(thread.providerName, equals('Provider With Long Name'));
      expect(thread.serviceName, equals('Complex Service Name'));
      expect(thread.lastMessage.length, greaterThan(50));
    });
  });
}
