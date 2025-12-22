import 'dart:async';
import 'package:universal_io/io.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../domain/models/chat_message.dart';
import '../../../../core/utils/image_compression_util.dart';

class ChatParticipant {
  const ChatParticipant({
    required this.id,
    required this.name,
    required this.role,
    this.avatarUrl,
  });

  final String id;
  final String name;
  final ChatParticipantRole role;
  final String? avatarUrl;
}

class ChatRepository {
  ChatRepository({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
    FirebaseFunctions? functions,
    ImagePicker? imagePicker,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance,
        _functions = functions ?? FirebaseFunctions.instance,
        _imagePicker = imagePicker ?? ImagePicker();

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final FirebaseFunctions _functions;
  final ImagePicker _imagePicker;

  CollectionReference<Map<String, dynamic>> _messagesCollection(String jobId) {
    return _firestore
        .collection('bookings')
        .doc(jobId)
        .collection('messages');
  }

  Stream<List<ChatMessage>> watchMessages(String jobId) {
    final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 7));
    return _messagesCollection(jobId)
        .where('sentAt', isGreaterThan: Timestamp.fromDate(sevenDaysAgo))
        .orderBy('sentAt', descending: true)
        .limit(200)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map(ChatMessage.fromFirestore)
            .toList(growable: false));
  }

  Future<void> sendTextMessage({
    required String jobId,
    required ChatParticipant sender,
    required ChatParticipant recipient,
    required String jobTitle,
    required String text,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return;
    }
    await _persistMessage(
      jobId: jobId,
      sender: sender,
      recipient: recipient,
      jobTitle: jobTitle,
      message: trimmed,
      type: MessageType.text,
    );
  }

  Future<void> pickAndSendImage({
    required String jobId,
    required ChatParticipant sender,
    required ChatParticipant recipient,
    required String jobTitle,
    ImageSource source = ImageSource.gallery,
  }) async {
    final file = await _imagePicker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1920,
      maxHeight: 1920,
    );
    if (file == null) {
      return;
    }

    try {
      final imageUrl = await _uploadImage(jobId, file);
      await _persistMessage(
        jobId: jobId,
        sender: sender,
        recipient: recipient,
        jobTitle: jobTitle,
        message: 'Image',
        type: MessageType.image,
        imageUrl: imageUrl,
        metadata: <String, dynamic>{
          'contentType': 'image/jpeg',
        },
      );
    } on Object catch (error, stackTrace) {
      debugPrint('❌ Failed to send chat image: $error');
      debugPrint('$stackTrace');
      rethrow;
    }
  }

  Future<void> _persistMessage({
    required String jobId,
    required ChatParticipant sender,
    required ChatParticipant recipient,
    required String jobTitle,
    required String message,
    required MessageType type,
    String? imageUrl,
    Map<String, dynamic>? metadata,
  }) async {
    final messages = _messagesCollection(jobId);
    final docRef = messages.doc();
    final now = DateTime.now();

    final chatMessage = ChatMessage(
      id: docRef.id,
      jobId: jobId,
      senderId: sender.id,
      senderName: sender.name,
      senderRole: sender.role,
      receiverId: recipient.id,
      receiverRole: recipient.role,
      message: message,
      type: type,
      sentAt: now,
      imageUrl: imageUrl,
      metadata: metadata,
      readBy: <String>[sender.id],
    );

    await docRef.set(chatMessage.toFirestore());

    await _firestore.collection('bookings').doc(jobId).set(<String, dynamic>{
      'lastMessage': message,
      'lastMessageAt': Timestamp.fromDate(now),
      'lastMessageSenderId': sender.id,
      'lastMessageSenderRole': sender.role.firestoreValue,
      'lastMessagePreviewType': type.name,
    }, SetOptions(merge: true));

    await _triggerPushNotification(
      jobId: jobId,
      jobTitle: jobTitle,
      messageId: docRef.id,
      sender: sender,
      recipient: recipient,
      body: type == MessageType.text ? message : '📷 Sent a photo',
    );
  }

  Future<String> _uploadImage(String jobId, XFile file) async {
    final storageRef = _storage
        .ref()
        .child('job_chats')
        .child(jobId)
        .child('${DateTime.now().millisecondsSinceEpoch}_${file.name}');

    // Compress image before upload to reduce file size and improve upload speed
    final imageFile = File(file.path);
    final compressedFile = await ImageCompressionUtil.compressImage(imageFile);
    final bytes = await compressedFile.readAsBytes();

    final snapshot = await storageRef.putData(
      bytes,
      SettableMetadata(
        contentType: _deriveContentType(file),
      ),
    );
    return snapshot.ref.getDownloadURL();
  }

  String _deriveContentType(XFile file) {
    final name = file.name.toLowerCase();
    if (name.endsWith('.png')) {
      return 'image/png';
    }
    if (name.endsWith('.gif')) {
      return 'image/gif';
    }
    if (name.endsWith('.webp')) {
      return 'image/webp';
    }
    if (name.endsWith('.heic') || name.endsWith('.heif')) {
      return 'image/heic';
    }
    return 'image/jpeg';
  }

  Future<void> markMessagesAsRead({
    required String jobId,
    required String userId,
  }) async {
    final recent = await _messagesCollection(jobId)
        .orderBy('sentAt', descending: true)
        .limit(50)
        .get();

    final batch = _firestore.batch();
    for (final doc in recent.docs) {
      final data = doc.data();
      final readBy = List<String>.from(data['readBy'] ?? const <String>[]);
      if (!readBy.contains(userId)) {
        batch.update(doc.reference, <String, dynamic>{
          'readBy': FieldValue.arrayUnion(<String>[userId]),
        });
      }
    }

    await batch.commit();
  }

  Future<void> _triggerPushNotification({
    required String jobId,
    required String jobTitle,
    required String messageId,
    required ChatParticipant sender,
    required ChatParticipant recipient,
    required String body,
  }) async {
    // On web, callable Cloud Functions frequently fail in local/dev setups (CORS/auth/appcheck),
    // and push notification delivery is handled separately for mobile.
    if (kIsWeb) {
      return;
    }

    try {
      final callable = _functions.httpsCallable('sendChatNotification');
      await callable.call(<String, dynamic>{
        'jobId': jobId,
        'jobTitle': jobTitle,
        'messageId': messageId,
        'senderId': sender.id,
        'senderName': sender.name,
        'senderRole': sender.role.firestoreValue,
        'receiverId': recipient.id,
        'receiverRole': recipient.role.firestoreValue,
        'body': body,
      });
    } catch (error, stackTrace) {
      debugPrint('⚠️ Chat notification trigger failed: $error');
      debugPrint('$stackTrace');
    }
  }
}

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository();
});
