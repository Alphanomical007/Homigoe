import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:customer_app/features/bookings/data/booking_repository.dart';
import 'package:customer_app/features/bookings/models/booking.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('BookingRepository', () {
    test('creates booking document with provider metadata', () async {
      final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();
      const _TestUser mockUser = _TestUser(
        uid: 'demo-user-123',
        email: 'demo.customer@app.test',
        displayName: 'Demo Customer',
        phoneNumber: '+1 404 555 0198',
      );
      final FirebaseAuth auth = _TestFirebaseAuth(mockUser);

      final BookingRepository repository = BookingRepository(
        firestore: firestore,
        auth: auth,
      );

      final DateTime scheduledAt = DateTime.now().add(const Duration(days: 2));
      final BookingSubmission submission = BookingSubmission(
        serviceId: 'service-123',
        serviceName: 'AC Service & Repair',
        serviceDescription: 'Deep cleaning and coolant top-up',
        serviceIcon: 'ac-service',
        amount: 1499,
        currency: 'INR',
        scheduledAt: scheduledAt,
        timeSlot: '10:00 AM - 11:00 AM',
        address: '221B Baker Street, London',
        instructions: 'Please call 10 minutes before arrival.',
        serviceCategory: 'AC Service & Repair',
        preferredProviderId: null,
      );

      final BookingCreationResult result = await repository.createBooking(submission);

      final Map<String, dynamic> data =
          (await firestore.collection('bookings').doc(result.bookingId).get()).data()!;

      expect(data['customerId'], equals(mockUser.uid));
      expect(data['serviceId'], equals('service-123'));
      expect(data['serviceName'], equals('AC Service & Repair'));
      expect(data['status'], equals(BookingStatus.paymentProcessing.firestoreValue));
      expect(data['dispatch_metadata'], isNotNull);
    });
  });
}

class _TestFirebaseAuth implements FirebaseAuth {
  _TestFirebaseAuth(this._user);

  final User _user;

  @override
  User? get currentUser => _user;

  @override
  noSuchMethod(Invocation invocation) => null;
}

class _TestUser implements User {
  const _TestUser({
    required this.uid,
    this.email,
    this.displayName,
    this.phoneNumber,
    this.photoURL,
  });

  @override
  final String uid;

  @override
  final String? email;

  @override
  final String? displayName;

  @override
  final String? phoneNumber;

  @override
  final String? photoURL;

  @override
  noSuchMethod(Invocation invocation) => null;
}
