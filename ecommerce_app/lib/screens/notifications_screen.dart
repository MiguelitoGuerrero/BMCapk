import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final User? _user = FirebaseAuth.instance.currentUser;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _hasMarkedAsRead = false; // Track if we've already marked notifications as read
  bool _isMarkingAsRead = false; // Prevent concurrent calls

  Future<void> _markNotificationsAsReadOnce(List<QueryDocumentSnapshot> docs) async {
    if (_user == null || _hasMarkedAsRead || _isMarkingAsRead) return;
    
    _isMarkingAsRead = true;
    
    try {
      // Only mark unread notifications as read
      final unreadDocs = docs.where((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return data['isRead'] == false || data['isRead'] == null;
      }).toList();
      
      if (unreadDocs.isNotEmpty && mounted) {
        final batch = _firestore.batch();
        for (var doc in unreadDocs) {
          batch.update(doc.reference, {'isRead': true});
        }
        await batch.commit();
        if (mounted) {
          setState(() {
            _hasMarkedAsRead = true;
          });
        }
      }
    } catch (e) {
      print('Error marking notifications as read: $e');
    } finally {
      if (mounted) {
        _isMarkingAsRead = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Debug: Print current user ID
    print('NotificationsScreen - Current user ID: ${_user?.uid}');
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
      ),
      body: _user == null
          ? const Center(child: Text('Please log in.'))
          : StreamBuilder<QuerySnapshot>(
              stream: _firestore
                  .collection('notifications')
                  .where('userId', isEqualTo: _user!.uid)
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              // Debug: Print user ID
              // This will help verify the userId matches
              // print('Current user ID: ${_user!.uid}'),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error: ${snapshot.error}',
                      style: const TextStyle(color: Colors.red),
                    ),
                  );
                }
                
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('You have no notifications.'));
                }
                
                final docs = snapshot.data!.docs;

                // Debug: Print notification count
                print('Notifications found: ${docs.length}');
                for (var doc in docs) {
                  final data = doc.data() as Map<String, dynamic>;
                  print('Notification: ${data['title']}, isRead: ${data['isRead']}, userId: ${data['userId']}');
                }

                // Mark as read only after data is loaded and connection is active, and only once
                // Use a longer delay to ensure notifications are displayed first
                if (snapshot.connectionState == ConnectionState.active && 
                    !_hasMarkedAsRead && 
                    !_isMarkingAsRead &&
                    mounted &&
                    docs.isNotEmpty) {
                  // Use a longer delay to ensure the UI is fully built and visible
                  Future.delayed(const Duration(seconds: 2), () {
                    if (mounted && !_hasMarkedAsRead && docs.isNotEmpty) {
                      _markNotificationsAsReadOnce(docs);
                    }
                  });
                }
                
                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    final timestamp = (data['createdAt'] as Timestamp?);
                    final formattedDate = timestamp != null
                        ? DateFormat('MM/dd/yy hh:mm a').format(timestamp.toDate())
                        : '';

                    final bool wasUnread = data['isRead'] == false;
                    return ListTile(
                      leading: wasUnread
                          ? const Icon(Icons.circle, color: Colors.deepPurple, size: 12)
                          : const Icon(Icons.circle_outlined, color: Colors.grey, size: 12),
                      title: Text(
                        data['title'] ?? 'No Title',
                        style: TextStyle(
                          fontWeight: wasUnread ? FontWeight.bold : FontWeight.normal,
                          color: Colors.white, // Ensure text is visible in dark mode
                        ),
                      ),
                      subtitle: Text(
                        '${data['body'] ?? ''}\n$formattedDate',
                        style: const TextStyle(color: Colors.grey), // Ensure subtitle is visible
                      ),
                      isThreeLine: true,
                    );
                  },
                );
              },
            ),
    );
  }
}

