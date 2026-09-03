/*
==========================================
SellTrack V1
File : notification_screen.dart
Version : 2.6 (Flexible Text/Image Support)
Status : READY
Author : OpenAI + Quân
==========================================
*/

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationItem {
  final String id;
  final String title;
  final String type;
  final String message;
  final String? fileUrl;
  final String? fileType;
  final DateTime? createdAt;
  final List<String> targetUsers;
  final List<String> readBy;

  NotificationItem({
    required this.id,
    required this.title,
    required this.type,
    required this.message,
    this.fileUrl,
    this.fileType,
    this.createdAt,
    required this.targetUsers,
    required this.readBy,
  });

  bool isReadBy(String userCode) {
    return readBy.contains(userCode);
  }

  factory NotificationItem.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};

    return NotificationItem(
      id: doc.id,
      title: data['title']?.toString() ?? '',
      type: data['type']?.toString() ?? 'Deployment',
      message: data['message']?.toString() ?? '',
      fileUrl: data['fileUrl']?.toString(),
      fileType: data['fileType']?.toString(),
      createdAt: data['createdAt'] is Timestamp
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
      targetUsers: List<String>.from(
        data['targetUsers'] ?? [],
      ),
      readBy: List<String>.from(
        data['readBy'] ?? [],
      ),
    );
  }
}

// ============================================================
// NOTIFICATION SERVICE
// ============================================================

class NotificationService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>>
  get _collection =>
      _firestore.collection('notifications');

  // ============================================================
  // Watch notifications for current user
  // ============================================================

  Stream<List<NotificationItem>> watchNotifications(
    String userCode,
  ) {
    return _collection
        .where(
          'targetUsers',
          arrayContains: userCode,
        )
        .snapshots()
        .map((snapshot) {
      final notifications = snapshot.docs
          .map(
            (doc) => NotificationItem.fromDocument(doc),
          )
          .toList();

      // Newest first
      notifications.sort((a, b) {
        final aDate = a.createdAt;
        final bDate = b.createdAt;

        if (aDate == null && bDate == null) {
          return 0;
        }

        if (aDate == null) {
          return 1;
        }

        if (bDate == null) {
          return -1;
        }

        return bDate.compareTo(aDate);
      });

      return notifications;
    });
  }

  // ============================================================
  // Mark notification as read
  // ============================================================

  Future<void> markAsRead({
    required String notificationId,
    required String userCode,
  }) async {
    await _collection
        .doc(notificationId)
        .update({
      'readBy': FieldValue.arrayUnion([
        userCode,
      ]),
    });
  }
}

// ============================================================
// NOTIFICATION SCREEN
// ============================================================

class NotificationScreen extends StatelessWidget {
  final String userCode;

  const NotificationScreen({
    super.key,
    required this.userCode,
  });

  @override
  Widget build(BuildContext context) {
    final notificationService =
        NotificationService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        centerTitle: true,
      ),
      body: StreamBuilder<List<NotificationItem>>(
        stream: notificationService
            .watchNotifications(userCode),
        builder: (context, snapshot) {
          // ----------------------------------------------------
          // Loading
          // ----------------------------------------------------

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // ----------------------------------------------------
          // Error
          // ----------------------------------------------------

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Unable to load notifications.\n\n'
                  '${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final notifications =
              snapshot.data ?? [];

          // ----------------------------------------------------
          // Empty
          // ----------------------------------------------------

          if (notifications.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.notifications_none,
                    size: 60,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'No notifications',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            );
          }

          // ----------------------------------------------------
          // Notification list
          // ----------------------------------------------------

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: notifications.length,
            separatorBuilder: (_, __) =>
                const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final notification =
                  notifications[index];

              final isRead =
                  notification.isReadBy(userCode);

              return _NotificationCard(
                notification: notification,
                isRead: isRead,
                onTap: () async {
                  // Mark as read first
                  if (!isRead) {
                    await notificationService
                        .markAsRead(
                      notificationId:
                          notification.id,
                      userCode: userCode,
                    );
                  }

                  if (!context.mounted) {
                    return;
                  }

                  // Show notification detail
                  await showDialog(
                    context: context,
                    builder: (_) {
                      return AlertDialog(
                        title: Text(
                          notification.title,
                        ),
                        content:
                            SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,
                            children: [
                              if (notification
                                  .type
                                  .isNotEmpty)
                                Padding(
                                  padding:
                                      const EdgeInsets
                                          .only(
                                    bottom: 12,
                                  ),
                                  child: Text(
                                    notification.type,
                                    style:
                                        TextStyle(
                                      color: Colors
                                          .blue
                                          .shade700,
                                      fontWeight:
                                          FontWeight
                                              .bold,
                                    ),
                                  ),
                                ),
                              
                              // Chỉ hiển thị text message nếu có nội dung
                              if (notification.message.trim().isNotEmpty) ...[
                                Text(
                                  notification.message,
                                  style: const TextStyle(fontSize: 15),
                                ),
                              ],
                              
                              // Hiển thị ảnh trực quan nếu có fileUrl hợp lệ
                              if (notification.fileUrl != null &&
                                  notification.fileUrl!.trim().isNotEmpty) ...[
                                if (notification.message.trim().isNotEmpty)
                                  const SizedBox(height: 16),
                                
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.network(
                                    notification.fileUrl!,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    loadingBuilder: (context, child, loadingProgress) {
                                      if (loadingProgress == null) return child;
                                      return Container(
                                        height: 200,
                                        alignment: Alignment.center,
                                        child: CircularProgressIndicator(
                                          value: loadingProgress.expectedTotalBytes != null
                                              ? loadingProgress.cumulativeBytesLoaded /
                                                  loadingProgress.expectedTotalBytes!
                                              : null,
                                        ),
                                      );
                                    },
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        height: 150,
                                        color: Colors.grey.shade200,
                                        alignment: Alignment.center,
                                        child: const Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(Icons.broken_image, color: Colors.grey, size: 40),
                                            SizedBox(height: 8),
                                            Text('Không thể tải hình ảnh', style: TextStyle(color: Colors.grey)),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(
                                context,
                              );
                            },
                            child:
                                const Text('Close'),
                          ),
                        ],
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

// ============================================================
// NOTIFICATION CARD
// ============================================================

class _NotificationCard
    extends StatelessWidget {
  final NotificationItem notification;
  final bool isRead;
  final VoidCallback onTap;

  const _NotificationCard({
    required this.notification,
    required this.isRead,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasMessage = notification.message.trim().isNotEmpty;
    final hasImage = notification.fileUrl != null && notification.fileUrl!.trim().isNotEmpty;

    String subtitleText = notification.message;
    if (!hasMessage && hasImage) {
      subtitleText = '[Hình ảnh đính kèm]';
    }

    return Card(
      elevation: isRead ? 1 : 3,
      color: isRead
          ? Colors.white
          : Colors.blue.shade50,
      shape: RoundedRectangleBorder(
        borderRadius:
            BorderRadius.circular(14),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        leading: CircleAvatar(
          backgroundColor: isRead
              ? Colors.grey.shade200
              : Colors.blue.shade100,
          child: Icon(
            hasImage
                ? Icons.image
                : Icons.notifications,
            color: isRead
                ? Colors.grey
                : Colors.blue,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                notification.title,
                maxLines: 1,
                overflow:
                    TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: isRead
                      ? FontWeight.w500
                      : FontWeight.bold,
                ),
              ),
            ),

            // Unread red dot
            if (!isRead)
              Container(
                width: 9,
                height: 9,
                decoration:
                    const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
        subtitle: Padding(
          padding:
              const EdgeInsets.only(top: 5),
          child: Text(
            subtitleText,
            maxLines: 2,
            overflow:
                TextOverflow.ellipsis,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right,
        ),
        onTap: onTap,
      ),
    );
  }
}