import 'dart:convert';
import 'package:universal_io/io.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Service for exporting user data (GDPR compliance)
/// Allows users to download all their personal data in JSON format
class DataExportService {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  DataExportService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  /// Export all user data to a JSON file
  /// Returns the file path of the exported data
  Future<String> exportUserData() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('User not authenticated');
    }

    final userId = user.uid;
    final userData = await _collectUserData(userId);
    
    // Convert to JSON
    final jsonData = json.encode(userData);
    
    // Save to file
    final directory = await getTemporaryDirectory();
    final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
    final file = File('${directory.path}/homigoe_user_data_$timestamp.json');
    await file.writeAsString(jsonData);
    
    return file.path;
  }

  /// Export and share user data via native share dialog
  Future<void> exportAndShareUserData() async {
    final filePath = await exportUserData();
    final file = XFile(filePath);
    
    // ignore: deprecated_member_use
    await Share.shareXFiles(
      [file],
      subject: 'Homigoe User Data Export',
      text: 'Your personal data export from Homigoe',
    );
  }

  /// Collect all user data from Firestore
  Future<Map<String, dynamic>> _collectUserData(String userId) async {
    final Map<String, dynamic> data = {
      'exportDate': DateTime.now().toIso8601String(),
      'userId': userId,
    };

    // 1. User profile
    try {
      final profileDoc = await _firestore.collection('users').doc(userId).get();
      if (profileDoc.exists) {
        data['profile'] = profileDoc.data();
      }
    } catch (e) {
      data['profile'] = {'error': e.toString()};
    }

    // 2. Bookings
    try {
      final bookingsSnapshot = await _firestore
          .collection('bookings')
          .where('customerId', isEqualTo: userId)
          .get();
      data['bookings'] = bookingsSnapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList();
    } catch (e) {
      data['bookings'] = {'error': e.toString()};
    }

    // 3. Reviews
    try {
      final reviewsSnapshot = await _firestore
          .collection('reviews')
          .where('customerId', isEqualTo: userId)
          .get();
      data['reviews'] = reviewsSnapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList();
    } catch (e) {
      data['reviews'] = {'error': e.toString()};
    }

    // 4. Wallet transactions
    try {
      final transactionsSnapshot = await _firestore
          .collection('wallet_transactions')
          .where('userId', isEqualTo: userId)
          .get();
      data['walletTransactions'] = transactionsSnapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList();
    } catch (e) {
      data['walletTransactions'] = {'error': e.toString()};
    }

    // 5. Addresses
    try {
      final addressesSnapshot = await _firestore
          .collection('addresses')
          .where('userId', isEqualTo: userId)
          .get();
      data['addresses'] = addressesSnapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList();
    } catch (e) {
      data['addresses'] = {'error': e.toString()};
    }

    // 6. Favorites
    try {
      final favoritesSnapshot = await _firestore
          .collection('favorites')
          .where('userId', isEqualTo: userId)
          .get();
      data['favorites'] = favoritesSnapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList();
    } catch (e) {
      data['favorites'] = {'error': e.toString()};
    }

    // 7. Chat conversations
    try {
      final chatsSnapshot = await _firestore
          .collection('chats')
          .where('customerId', isEqualTo: userId)
          .get();
      data['chatConversations'] = chatsSnapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList();
    } catch (e) {
      data['chatConversations'] = {'error': e.toString()};
    }

    // 8. Support tickets
    try {
      final ticketsSnapshot = await _firestore
          .collection('support_tickets')
          .where('userId', isEqualTo: userId)
          .get();
      data['supportTickets'] = ticketsSnapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList();
    } catch (e) {
      data['supportTickets'] = {'error': e.toString()};
    }

    return data;
  }

  /// Get a summary of data to be exported (for preview)
  Future<Map<String, int>> getDataSummary() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('User not authenticated');
    }

    final userId = user.uid;
    final summary = <String, int>{};

    try {
      final bookingsCount = await _firestore
          .collection('bookings')
          .where('customerId', isEqualTo: userId)
          .count()
          .get();
      summary['bookings'] = bookingsCount.count ?? 0;
    } catch (e) {
      summary['bookings'] = 0;
    }

    try {
      final reviewsCount = await _firestore
          .collection('reviews')
          .where('customerId', isEqualTo: userId)
          .count()
          .get();
      summary['reviews'] = reviewsCount.count ?? 0;
    } catch (e) {
      summary['reviews'] = 0;
    }

    try {
      final transactionsCount = await _firestore
          .collection('wallet_transactions')
          .where('userId', isEqualTo: userId)
          .count()
          .get();
      summary['transactions'] = transactionsCount.count ?? 0;
    } catch (e) {
      summary['transactions'] = 0;
    }

    try {
      final addressesCount = await _firestore
          .collection('addresses')
          .where('userId', isEqualTo: userId)
          .count()
          .get();
      summary['addresses'] = addressesCount.count ?? 0;
    } catch (e) {
      summary['addresses'] = 0;
    }

    return summary;
  }
}
