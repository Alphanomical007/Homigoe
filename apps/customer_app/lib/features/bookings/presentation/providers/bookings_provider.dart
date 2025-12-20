import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/booking.dart';

/// Provider to get a single booking by ID
final bookingDetailProvider = FutureProvider.family<Booking, String>((ref, bookingId) async {
  final firestore = FirebaseFirestore.instance;
  final doc = await firestore.collection('bookings').doc(bookingId).get();
  
  if (!doc.exists) {
    throw Exception('Booking not found');
  }
  
  return Booking.fromFirestore(doc.data()!, doc.id);
});

/// Stream provider for real-time booking updates
final bookingStreamProvider = StreamProvider.family<Booking, String>((ref, bookingId) {
  final firestore = FirebaseFirestore.instance;
  return firestore.collection('bookings').doc(bookingId).snapshots().map(
    (snapshot) {
      if (!snapshot.exists) {
        throw Exception('Booking not found');
      }
      return Booking.fromFirestore(snapshot.data()!, snapshot.id);
    },
  );
});

/// Provider to get all bookings for current user
final allBookingsProvider = FutureProvider<List<Booking>>((ref) async {
  final firestore = FirebaseFirestore.instance;
  final docs = await firestore.collection('bookings').get();
  return docs.docs
      .map((doc) => Booking.fromFirestore(doc.data(), doc.id))
      .toList();
});

/// Stream provider for real-time all bookings
final allBookingsStreamProvider = StreamProvider<List<Booking>>((ref) {
  final firestore = FirebaseFirestore.instance;
  return firestore.collection('bookings').snapshots().map(
    (snapshot) {
      return snapshot.docs
          .map((doc) => Booking.fromFirestore(doc.data(), doc.id))
          .toList();
    },
  );
});


