# Testing Patterns & Best Practices

**Status**: 194/194 tests passing (100% pass rate) ✅

This document outlines the reusable testing patterns established while achieving 100% test coverage in the customer app.

---

## Table of Contents

1. [Firebase Auth Mocking](#firebase-auth-mocking)
2. [Riverpod Provider Overrides](#riverpod-provider-overrides)
3. [Firestore Timestamp Mocking](#firestore-timestamp-mocking)
4. [Widget Test Helpers](#widget-test-helpers)
5. [Common Pitfalls & Solutions](#common-pitfalls--solutions)
6. [Model Serialization Testing](#model-serialization-testing)

---

## Firebase Auth Mocking

### Problem
Tests fail with `[core/no-app] No Firebase App '[DEFAULT]' has been created` when testing widgets that depend on Firebase Auth.

### Solution
Create mock Firebase Auth classes and override providers:

```dart
// Mock classes (add at end of test file)
class _MockFirebaseAuth extends Mock implements FirebaseAuth {
  final User? mockUser;
  
  _MockFirebaseAuth([this.mockUser]);
  
  @override
  User? get currentUser => mockUser;
  
  @override
  Stream<User?> authStateChanges() {
    return Stream.value(mockUser);
  }
  
  @override
  Stream<User?> userChanges() {
    return Stream.value(mockUser);
  }
}

class _MockUser extends Mock implements User {
  @override
  String get uid => 'test-user-123';
  
  @override
  String? get email => 'test@example.com';
  
  @override
  String? get displayName => 'Test User';
}

// Usage in test
final mockUser = _MockUser();
final mockFirebaseAuth = _MockFirebaseAuth(mockUser);

Widget createTestWidget() {
  return ProviderScope(
    overrides: [
      firebaseAuthProvider.overrideWithValue(mockFirebaseAuth),
      currentUserIdProvider.overrideWith((ref) => 'test-user-123'),
    ],
    child: MaterialApp(
      home: YourWidget(),
    ),
  );
}
```

**Example**: See `transaction_history_page_test.dart`

---

## Riverpod Provider Overrides

### Stream Providers

For providers that return streams of data:

```dart
// Override with empty stream
transactionHistoryProvider(userId).overrideWith(
  (ref) async* {
    yield [];
  },
)

// Override with mock data
transactionHistoryProvider(userId).overrideWith(
  (ref) async* {
    yield [mockTransaction1, mockTransaction2];
  },
)
```

### Future Providers

For providers that return futures:

```dart
// Override with null
getTransactionProvider(transactionId).overrideWith(
  (ref) async => null,
)

// Override with mock data
getTransactionProvider(transactionId).overrideWith(
  (ref) async => mockTransaction,
)
```

### Family Providers

When overriding family providers, always pass the parameter:

```dart
// ❌ Wrong - will throw error
getTransactionProvider.overrideWith(...)

// ✅ Correct - pass the parameter
getTransactionProvider(transactionId).overrideWith(...)
```

**Examples**: 
- `payment_failure_page_test.dart`
- `payment_success_page_test.dart`

---

## Firestore Timestamp Mocking

### Problem
Model tests fail with `NoSuchMethodError: Class 'DateTime' has no instance method 'toDate()'` when testing Firestore deserialization.

### Solution
Create a mock Timestamp class that mimics Firestore's Timestamp API:

```dart
class _MockTimestamp {
  final DateTime _dateTime;
  
  _MockTimestamp(this._dateTime);
  
  DateTime toDate() => _dateTime;
}

// Usage in test
test('fromFirestore deserializes correctly', () {
  final now = DateTime(2025, 1, 1);
  final mockTimestamp = _MockTimestamp(now);
  
  final firestoreData = {
    'id': 'txn_123',
    'createdAt': mockTimestamp,  // Use mock instead of DateTime
    'amount': 100.0,
  };
  
  final transaction = Transaction.fromFirestore(firestoreData, 'txn_123');
  expect(transaction.createdAt, equals(now));
});
```

**Example**: See `transaction_test.dart`

---

## Widget Test Helpers

### createTestWidget() Pattern

Encapsulate widget setup with provider overrides in a helper function:

```dart
Widget createTestWidget(String transactionId, {String? errorMessage}) {
  return ProviderScope(
    overrides: [
      // Override Firebase providers
      firebaseAuthProvider.overrideWithValue(mockFirebaseAuth),
      currentUserIdProvider.overrideWith((ref) => 'test-user-123'),
      
      // Override data providers
      getTransactionProvider(transactionId).overrideWith(
        (ref) async => null,
      ),
      
      // Add error provider if needed
      if (errorMessage != null)
        paymentErrorProvider.overrideWith((ref) => errorMessage),
    ],
    child: MaterialApp(
      home: PaymentFailurePage(transactionId: transactionId),
    ),
  );
}

// Usage
testWidgets('renders error message', (tester) async {
  await tester.pumpWidget(
    createTestWidget('txn_123', errorMessage: 'Payment failed'),
  );
  await tester.pump();
  
  expect(find.text('Payment failed'), findsOneWidget);
});
```

**Benefits**:
- Reduces code duplication
- Makes tests more readable
- Easier to maintain provider overrides
- Consistent test setup

---

## Common Pitfalls & Solutions

### 1. pumpAndSettle() Timeouts

**Problem**: Tests hang indefinitely waiting for animations/async operations.

**Cause**: Pages with real providers have continuous async operations (streams, timers).

**Solution**: Use `pump()` instead of `pumpAndSettle()` when testing with mocked providers:

```dart
// ❌ Avoid - may timeout with async providers
await tester.pumpWidget(widget);
await tester.pumpAndSettle();

// ✅ Prefer - single frame render
await tester.pumpWidget(widget);
await tester.pump();
```

**When to use each**:
- `pump()`: Single frame update, use with mocked data
- `pumpAndSettle()`: Wait for all animations, use only when necessary and with stable state

---

### 2. Provider Not Overridden

**Problem**: Tests fail with Firestore errors even with provider overrides.

**Cause**: Missing provider override or incorrect family parameter.

**Solution**: Ensure all providers accessed by the widget are overridden:

```dart
// Check which providers the widget uses
// Override ALL of them, including nested dependencies

overrides: [
  // Direct dependencies
  currentUserIdProvider.overrideWith((ref) => 'test-user-123'),
  
  // Indirect dependencies (providers that currentUserIdProvider uses)
  firebaseAuthProvider.overrideWithValue(mockFirebaseAuth),
  
  // Data providers with family parameters
  transactionHistoryProvider('test-user-123').overrideWith(...),
]
```

---

### 3. Null Values in Firestore Maps

**Problem**: Tests expect null optional fields to be excluded from Firestore maps, but `toFirestore()` includes them.

**Cause**: Direct inclusion of nullable fields in map literal.

**Solution**: Conditionally add optional fields only if not null:

```dart
// ❌ Wrong - includes null values
Map<String, dynamic> toFirestore() {
  return {
    'requiredField': requiredField,
    'optionalField': optionalField,  // May be null
  };
}

// ✅ Correct - excludes null values
Map<String, dynamic> toFirestore() {
  final map = <String, dynamic>{
    'requiredField': requiredField,
  };
  
  if (optionalField != null) {
    map['optionalField'] = optionalField!;
  }
  
  return map;
}
```

**Examples**: `chat_thread.dart`, `message.dart`

---

## Model Serialization Testing

### Testing fromFirestore()

```dart
test('fromFirestore deserializes correctly', () {
  final mockTimestamp = _MockTimestamp(DateTime(2025, 1, 1));
  
  final firestoreData = {
    'id': 'model_123',
    'name': 'Test Model',
    'createdAt': mockTimestamp,
    'optionalField': 'value',
  };
  
  final model = Model.fromFirestore(firestoreData, 'model_123');
  
  expect(model.id, equals('model_123'));
  expect(model.name, equals('Test Model'));
  expect(model.createdAt, equals(DateTime(2025, 1, 1)));
  expect(model.optionalField, equals('value'));
});
```

### Testing toFirestore()

```dart
test('toFirestore serializes correctly', () {
  final model = Model(
    id: 'model_123',
    name: 'Test Model',
    createdAt: DateTime(2025, 1, 1),
    optionalField: null,  // Test null handling
  );
  
  final data = model.toFirestore();
  
  expect(data['name'], equals('Test Model'));
  expect(data['createdAt'], isA<Timestamp>());
  
  // Verify null optional fields are excluded
  expect(data.containsKey('optionalField'), equals(false));
});
```

### Testing Null Handling

```dart
test('handles null optional fields correctly', () {
  final mockTimestamp = _MockTimestamp(DateTime(2025, 1, 1));
  
  final firestoreData = {
    'id': 'model_123',
    'name': 'Test Model',
    'createdAt': mockTimestamp,
    // optionalField omitted
  };
  
  final model = Model.fromFirestore(firestoreData, 'model_123');
  
  expect(model.optionalField, isNull);
  
  // Verify round-trip doesn't add null fields
  final data = model.toFirestore();
  expect(data.containsKey('optionalField'), equals(false));
});
```

---

## Integration Test Patterns

### Basic Integration Test Structure

```dart
void main() {
  group('Screen Name Integration Tests', () {
    late MockFirebaseAuth mockFirebaseAuth;
    late MockUser mockUser;
    
    setUp(() {
      mockUser = MockUser();
      mockFirebaseAuth = MockFirebaseAuth(mockUser);
    });
    
    Widget createTestWidget() {
      return ProviderScope(
        overrides: [
          firebaseAuthProvider.overrideWithValue(mockFirebaseAuth),
          // Add other provider overrides
        ],
        child: MaterialApp(
          home: YourScreen(),
        ),
      );
    }
    
    testWidgets('renders correctly', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();
      
      expect(find.byType(YourScreen), findsOneWidget);
    });
    
    testWidgets('handles user interaction', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();
      
      await tester.tap(find.byIcon(Icons.some_icon));
      await tester.pump();
      
      // Verify interaction result
      expect(find.text('Expected Result'), findsOneWidget);
    });
  });
}
```

---

## Quick Reference

### Essential Imports

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
```

### Test File Structure

```dart
void main() {
  group('Component Tests', () {
    // Setup
    setUp(() { });
    tearDown(() { });
    
    // Tests
    test('description', () { });
    testWidgets('description', (tester) async { });
  });
}

// Mock classes at end of file
class _MockFirebaseAuth extends Mock implements FirebaseAuth { }
class _MockUser extends Mock implements User { }
class _MockTimestamp {
  final DateTime _dateTime;
  _MockTimestamp(this._dateTime);
  DateTime toDate() => _dateTime;
}
```

---

## Test Execution

### Run All Tests
```bash
flutter test
```

### Run Specific Test File
```bash
flutter test test/path/to/test_file.dart
```

### Run with Coverage
```bash
flutter test --coverage
```

### Compact Output
```bash
flutter test --reporter compact
```

---

## Success Metrics

- ✅ **194/194 tests passing** (100% pass rate)
- ✅ All Firebase initialization errors resolved
- ✅ All provider dependency errors resolved
- ✅ All model serialization tests passing
- ✅ Consistent testing patterns established

---

## Contributing

When adding new tests:

1. **Follow established patterns** - Use the helper functions and mock classes
2. **Mock all Firebase dependencies** - Never rely on real Firebase in tests
3. **Override all providers** - Ensure no real Firestore calls are made
4. **Use pump() for mocked data** - Avoid pumpAndSettle() timeouts
5. **Test null handling** - Verify models handle missing optional fields
6. **Document new patterns** - Update this guide if you establish new patterns

---

**Last Updated**: November 10, 2025  
**Maintained By**: Development Team  
**Test Suite Version**: v1.0.0
