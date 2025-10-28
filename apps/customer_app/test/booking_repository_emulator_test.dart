import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:customer_app/features/bookings/data/booking_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('BookingRepository', () {
    test('creates booking document with provider metadata', () async {
      final FakeFirebaseFirestore firestore = FakeFirebaseFirestore();
      final MockUser mockUser = MockUser(
        uid: 'demo-user-123',
        email: 'demo.customer@app.test',
        displayName: 'Demo Customer',
        phoneNumber: '+1 404 555 0198',
      );
  final MockFirebaseAuth auth = MockFirebaseAuth(mockUser: mockUser, signedIn: true);

      final Map<String, dynamic> providerData = <String, dynamic>{
        'name': 'Velocity Cooling Pros',
        'phone': '+1 404 555 0198',
        'profileImageUrl': 'https://example.com/provider.png',
        'services': <String>['AC Service & Repair', 'Home Cleaning'],
        'serviceCategories': <String>['AC Service & Repair'],
        'isOnline': true,
        'rating': 4.8,
        'primaryService': 'AC Service & Repair',
      };

      await firestore.collection('providers').doc('provider-123').set(providerData);

      final BookingRepository repository = BookingRepository(
        firestore: firestore,
        auth: auth,
      );

      final DateTime scheduledAt = DateTime.now().add(const Duration(days: 2));
      final BookingSubmission submission = BookingSubmission(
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
      expect(data['providerId'], equals('provider-123'));
      expect(data['providerMatchStrategy'], equals('auto'));
      expect(data['providerMatchedServiceKey'], equals('ac-service-repair'));
      expect(data['providerServices'], contains('AC Service & Repair'));
      expect(data['providerServiceKeys'], contains('ac-service-repair'));
    });
  });
}
