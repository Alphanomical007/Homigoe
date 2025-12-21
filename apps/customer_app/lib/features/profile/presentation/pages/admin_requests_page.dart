import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AdminRequestsPage extends StatelessWidget {
  const AdminRequestsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Requests')),
      body: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            const TabBar(
              tabs: [
                Tab(text: 'Email Changes'),
                Tab(text: 'Delete Requests'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _RequestsList(
                    titleField: 'requestedEmail',
                    subtitleField: 'currentEmail',
                    collection: 'email_change_requests',
                  ),
                  _RequestsList(
                    titleField: 'email',
                    subtitleField: 'reason',
                    collection: 'account_deletion_requests',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestsList extends StatelessWidget {
  const _RequestsList({
    required this.collection,
    required this.titleField,
    required this.subtitleField,
  });

  final String collection;
  final String titleField;
  final String subtitleField;

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat.yMMMd().add_jm();

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection(collection)
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('No requests found'));
        }

        final docs = snapshot.data!.docs;
        return ListView.separated(
          itemCount: docs.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final data = docs[index].data();
            final status = (data['status'] ?? 'pending').toString();
            final created = data['createdAt'];
            final createdText = created is Timestamp
                ? formatter.format(created.toDate())
                : 'Unknown time';

            return ListTile(
              title: Text('${data[titleField] ?? 'N/A'}'),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (data[subtitleField] != null)
                    Text('${data[subtitleField]}'),
                  Text('Status: $status'),
                  Text('Created: $createdText'),
                ],
              ),
              trailing: PopupMenuButton<String>(
                onSelected: (value) => _updateStatus(docs[index].reference, value),
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'pending', child: Text('Pending')),
                  PopupMenuItem(value: 'approved', child: Text('Approved')),
                  PopupMenuItem(value: 'rejected', child: Text('Rejected')),
                  PopupMenuItem(value: 'done', child: Text('Done')),
                ],
                child: Chip(
                  label: Text(status),
                  backgroundColor: _statusColor(status),
                ),
              ),
            );
          },
        );
      },
    );
  }

  static Color _statusColor(String status) {
    switch (status) {
      case 'approved':
        return Colors.green.shade100;
      case 'rejected':
        return Colors.red.shade100;
      case 'done':
        return Colors.blue.shade100;
      default:
        return Colors.grey.shade200;
    }
  }

  Future<void> _updateStatus(DocumentReference ref, String status) {
    return ref.update({'status': status, 'updatedAt': FieldValue.serverTimestamp()});
  }
}
