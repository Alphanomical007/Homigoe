# Phase 2: Implementation Quick Start Guide

**Status:** 🚀 Ready to Begin
**Total Estimated LOC:** ~3,500-4,000
**Estimated Timeline:** 6-7 weeks

---

## 🎯 Quick Overview

Phase 2 builds on Phase 1's solid UI foundation by adding business logic, real-time features, and user engagement systems. The architecture remains clean and testable.

---

## 🔧 Implementation Order (Recommended)

### Week 1: Chat System Foundation
**Estimated Time:** 40 hours | **Estimated LOC:** 400-500

Start with chat because:
- Simplest to test independently
- No complex business logic
- Good for getting Riverpod provider patterns right
- Enables other features (notifications)

**Step 1.1: Create Chat Models**

File: `lib/features/chat/domain/models/message.dart`

```dart
import 'package:cloud_firestore/cloud_firestore.dart';

class Message {
  final String id;
  final String chatId;
  final String senderId;
  final String senderName;
  final String text;
  final DateTime timestamp;
  final bool read;
  final String? imageUrl;

  Message({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.timestamp,
    required this.read,
    this.imageUrl,
  });

  Message copyWith({
    String? id,
    String? chatId,
    String? senderId,
    String? senderName,
    String? text,
    DateTime? timestamp,
    bool? read,
    String? imageUrl,
  }) {
    return Message(
      id: id ?? this.id,
      chatId: chatId ?? this.chatId,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      text: text ?? this.text,
      timestamp: timestamp ?? this.timestamp,
      read: read ?? this.read,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  factory Message.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Message(
      id: doc.id,
      chatId: data['chatId'] ?? '',
      senderId: data['senderId'] ?? '',
      senderName: data['senderName'] ?? '',
      text: data['text'] ?? '',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      read: data['read'] ?? false,
      imageUrl: data['imageUrl'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'chatId': chatId,
      'senderId': senderId,
      'senderName': senderName,
      'text': text,
      'timestamp': Timestamp.fromDate(timestamp),
      'read': read,
      'imageUrl': imageUrl,
    };
  }
}
```

File: `lib/features/chat/domain/models/chat_thread.dart`

```dart
import 'package:cloud_firestore/cloud_firestore.dart';

class ChatThread {
  final String id;
  final String userId;
  final String providerId;
  final String serviceId;
  final String lastMessage;
  final DateTime lastMessageTime;
  final int unreadCount;

  ChatThread({
    required this.id,
    required this.userId,
    required this.providerId,
    required this.serviceId,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.unreadCount,
  });

  factory ChatThread.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ChatThread(
      id: doc.id,
      userId: data['userId'] ?? '',
      providerId: data['providerId'] ?? '',
      serviceId: data['serviceId'] ?? '',
      lastMessage: data['lastMessage'] ?? '',
      lastMessageTime: (data['lastMessageTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      unreadCount: data['unreadCount'] ?? 0,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'providerId': providerId,
      'serviceId': serviceId,
      'lastMessage': lastMessage,
      'lastMessageTime': Timestamp.fromDate(lastMessageTime),
      'unreadCount': unreadCount,
    };
  }
}
```

---

### Week 2: Payment Integration

**Estimated Time:** 50 hours | **Estimated LOC:** 600-700

Payment is high-ROI because:
- Directly revenue-generating
- Complex but well-documented
- Depends on existing checkout flow
- Enables booking completion

---

### Week 3: Booking Tracking

**Estimated Time:** 40 hours | **Estimated LOC:** 500-600

Booking tracking is critical because:
- Real-time features showcase
- Enhances user experience
- Depends on payment
- Enables reviews trigger

---

### Week 4: Reviews System

**Estimated Time:** 35 hours | **Estimated LOC:** 400-450

Reviews complement booking tracking:
- Post-booking trigger works
- Affects provider ratings
- Enables loyalty points

---

### Week 5: Loyalty Program

**Estimated Time:** 30 hours | **Estimated LOC:** 300-350

Loyalty drives engagement:
- User retention mechanism
- Gamification element
- Points calculation math

---

### Week 6: Referral Program

**Estimated Time:** 25 hours | **Estimated LOC:** 250-300

Referral is growth engine:
- Viral loop potential
- Share functionality
- Leaderboard display

---

### Week 7: Profile Enhancements

**Estimated Time:** 25 hours | **Estimated LOC:** 250-300

Profile polish closes the loop:
- Settings management
- History display
- User preferences

---

## 📂 Directory Structure to Create

```
lib/features/
├── chat/
│   ├── domain/
│   │   ├── models/
│   │   │   ├── message.dart
│   │   │   └── chat_thread.dart
│   │   └── repositories/
│   │       └── chat_repository.dart
│   ├── data/
│   │   └── datasources/
│   │       └── chat_firestore_datasource.dart
│   └── presentation/
│       ├── pages/
│       │   ├── chat_list_page.dart
│       │   └── chat_detail_page.dart
│       ├── providers/
│       │   └── chat_providers.dart
│       └── widgets/
│           ├── message_bubble.dart
│           ├── typing_indicator.dart
│           └── chat_input_field.dart
│
├── bookings/
│   ├── domain/
│   │   └── models/
│   │       └── booking_status.dart
│   ├── presentation/
│   │   ├── pages/
│   │   │   └── booking_tracker_page.dart
│   │   ├── providers/
│   │   │   └── booking_providers.dart
│   │   └── widgets/
│   │       ├── status_timeline.dart
│   │       └── provider_location_map.dart
│
├── payments/
│   ├── domain/
│   │   ├── models/
│   │   │   └── payment_method.dart
│   │   └── repositories/
│   │       └── payment_repository.dart
│   ├── presentation/
│   │   ├── pages/
│   │   │   └── payment_page.dart
│   │   ├── providers/
│   │   │   └── payment_providers.dart
│   │   └── widgets/
│   │       ├── payment_method_card.dart
│   │       └── payment_method_selector.dart
│
├── reviews/
│   ├── domain/
│   │   ├── models/
│   │   │   └── review.dart
│   │   └── repositories/
│   │       └── review_repository.dart
│   ├── presentation/
│   │   ├── pages/
│   │   │   ├── review_creation_page.dart
│   │   │   └── reviews_list_page.dart
│   │   ├── providers/
│   │   │   └── review_providers.dart
│   │   └── widgets/
│   │       ├── rating_stars.dart
│   │       └── review_card.dart
│
├── loyalty/
│   ├── domain/
│   │   ├── models/
│   │   │   └── loyalty_account.dart
│   │   └── repositories/
│   │       └── loyalty_repository.dart
│   ├── presentation/
│   │   ├── pages/
│   │   │   └── rewards_page.dart
│   │   ├── providers/
│   │   │   └── loyalty_providers.dart
│   │   └── widgets/
│   │       ├── points_balance_card.dart
│   │       └── tier_progress_card.dart
│
├── referral/
│   ├── domain/
│   │   ├── models/
│   │   │   └── referral.dart
│   │   └── repositories/
│   │       └── referral_repository.dart
│   ├── presentation/
│   │   ├── pages/
│   │   │   └── referral_page.dart
│   │   ├── providers/
│   │   │   └── referral_providers.dart
│   │   └── widgets/
│   │       ├── referral_code_card.dart
│   │       └── referral_leaderboard.dart
└── profile/
    ├── presentation/
    │   ├── pages/
    │   │   ├── profile_edit_page.dart
    │   │   ├── saved_addresses_page.dart
    │   │   ├── payment_methods_page.dart
    │   │   └── booking_history_page.dart
    │   ├── providers/
    │   │   └── profile_providers.dart
    └── widgets/
        ├── profile_header.dart
        └── settings_tile.dart
```

---

## 🔐 Firebase Security Rules Updates

### Firestore Security Rules:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Chat messages - only participants can access
    match /chats/{chatId}/messages/{messageId} {
      allow read: if request.auth.uid == resource.data.senderId ||
                     request.auth.uid in get(/databases/$(database)/documents/chats/$(chatId)).data.participants;
      allow create: if request.auth.uid == request.resource.data.senderId;
      allow update: if request.auth.uid == resource.data.senderId &&
                       request.resource.data.diff(resource.data).affectedKeys().hasOnly(['read']);
    }

    // Bookings - user and provider only
    match /bookings/{bookingId} {
      allow read: if request.auth.uid == resource.data.userId ||
                     request.auth.uid == resource.data.providerId;
      allow update: if request.auth.uid == resource.data.providerId;
      allow create: if request.auth.uid == request.resource.data.userId;
    }

    // Reviews - user created, anyone can read
    match /reviews/{reviewId} {
      allow read: if true;
      allow create: if request.auth.uid == request.resource.data.userId;
      allow update: if request.auth.uid == resource.data.userId;
    }

    // Payments - sensitive, only user and system
    match /payments/{paymentId} {
      allow read: if request.auth.uid == resource.data.userId;
      allow create: if request.auth.uid == request.resource.data.userId;
    }

    // Loyalty - user only
    match /loyalty/{userId} {
      allow read: if request.auth.uid == userId;
      allow update: if request.auth.uid == userId;
    }

    // Referrals - user only
    match /referrals/{userId} {
      allow read: if request.auth.uid == userId;
      allow update: if request.auth.uid == userId;
    }
  }
}
```

---

## 🚀 First Steps to Run

### 1. Create Feature Directories

```powershell
# From customer_app root
mkdir -p lib/features/chat/domain/models
mkdir -p lib/features/chat/domain/repositories
mkdir -p lib/features/chat/data/datasources
mkdir -p lib/features/chat/presentation/pages
mkdir -p lib/features/chat/presentation/providers
mkdir -p lib/features/chat/presentation/widgets

# Repeat for other features...
```

### 2. Create Models First

Start with Phase 2 Week 1 and create message and chat_thread models

### 3. Create Repository Interface

Define contract for data access

### 4. Create Riverpod Providers

Implement state management

### 5. Create UI Widgets

Build the presentation layer

### 6. Test Each Feature

Unit + Widget tests

### 7. Integrate with Existing Code

Wire into existing navigation

---

## 📊 Riverpod Provider Patterns for Phase 2

### Chat Provider Example:

```dart
final chatListProvider = StreamProvider<List<ChatThread>>((ref) {
  final userId = ref.watch(authProvider).value?.uid ?? '';
  return FirebaseFirestore.instance
      .collection('chats')
      .where('userId', isEqualTo: userId)
      .orderBy('lastMessageTime', descending: true)
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => ChatThread.fromFirestore(doc))
          .toList());
});

final messageStreamProvider = StreamProvider.family<List<Message>, String>((ref, chatId) {
  return FirebaseFirestore.instance
      .collection('chats/$chatId/messages')
      .orderBy('timestamp', descending: true)
      .limit(50)
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => Message.fromFirestore(doc))
          .toList());
});

final sendMessageProvider = FutureProvider.family<void, (String chatId, String text)>((ref, args) async {
  final userId = ref.watch(authProvider).value?.uid ?? '';
  final message = Message(
    id: '',
    chatId: args.$1,
    senderId: userId,
    senderName: '', // Get from user doc
    text: args.$2,
    timestamp: DateTime.now(),
    read: false,
  );
  await FirebaseFirestore.instance
      .collection('chats/${args.$1}/messages')
      .add(message.toFirestore());
});
```

---

## 🧪 Testing Strategy for Phase 2

### Unit Tests:

```dart
// test/features/chat/domain/models/message_test.dart
void main() {
  group('Message', () {
    test('Message.copyWith updates fields correctly', () {
      final message = Message(
        id: '1',
        chatId: 'chat1',
        senderId: 'user1',
        senderName: 'John',
        text: 'Hello',
        timestamp: DateTime.now(),
        read: false,
      );

      final updated = message.copyWith(read: true);

      expect(updated.read, true);
      expect(updated.text, 'Hello');
    });
  });
}
```

### Widget Tests:

```dart
// test/features/chat/presentation/widgets/message_bubble_test.dart
void main() {
  group('MessageBubble', () {
    testWidgets('MessageBubble renders message text', (WidgetTester tester) async {
      final message = Message(
        id: '1',
        chatId: 'chat1',
        senderId: 'user1',
        senderName: 'John',
        text: 'Hello World',
        timestamp: DateTime.now(),
        read: false,
      );

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: MessageBubble(message: message),
        ),
      ));

      expect(find.text('Hello World'), findsOneWidget);
    });
  });
}
```

---

## 📋 Checklist Before Starting Phase 2

- [ ] Phase 1 fully merged to main
- [ ] New `phase-2` branch created
- [ ] Team reviewed Phase 2 roadmap
- [ ] Firebase rules reviewed and ready
- [ ] Cloud functions tested locally
- [ ] Payment gateway credentials available
- [ ] Development environment configured
- [ ] Daily sync schedule established

---

## 🎯 Success Criteria for Phase 2

- ✅ 90%+ test coverage
- ✅ All features documented
- ✅ Zero critical bugs
- ✅ Performance < 3s load time
- ✅ User feedback > 4.5/5
- ✅ Ready for beta testing

---

## 📞 Support & Resources

- Riverpod Docs: https://riverpod.dev
- Firebase Docs: https://firebase.google.com/docs
- Flutter Best Practices: https://flutter.dev/docs/development/best-practices
- Code Review Guidelines: [Internal Wiki]
- Slack Channel: #homigo-phase2

---

**Ready to start Week 1?** 🚀

Next Step: Create directory structure and begin chat feature implementation.
