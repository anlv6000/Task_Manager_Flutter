import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'task_detail_screen.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  List<dynamic> notifications = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchNotifications();
  }

  Future<void> fetchNotifications() async {
    final data = await ApiService.getNotifications();
    setState(() {
      notifications = data;
      isLoading = false;
    });
  }

  Future<void> markAsRead(String id) async {
    final success = await ApiService.markAsRead(id);
    if (success) {
      setState(() {
        final idx = notifications.indexWhere((n) => n['_id'] == id);
        if (idx != -1) notifications[idx]['read'] = true;
      });
    }
  }

  void handleNotificationTap(Map<String, dynamic> noti) async {
    await markAsRead(noti['_id']);

    if (noti['type'] == 'assign_task' && noti['taskId'] != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => TaskDetailScreen(taskId: noti['taskId']),
        ),
      );
    } else if (noti['type'] == 'invite_project' && noti['projectId'] != null) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Lời mời tham gia dự án'),
          content: Text(noti['content'] ?? ''),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Từ chối'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                final success = await ApiService.acceptInvite(
                  noti['projectId'],
                  noti['_id'],
                );
                Navigator.pop(context);
                if (success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Đã tham gia dự án')),
                  );
                  setState(() {
                    notifications.removeWhere((n) => n['_id'] == noti['_id']);
                  });
                }
              },
              child: const Text('Chấp nhận'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thông báo'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 2,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : notifications.isEmpty
              ? const Center(
                  child: Text(
                    'Không có thông báo nào',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: notifications.length,
                  itemBuilder: (context, index) {
                    final noti = notifications[index];
                    return Card(
                      elevation: 4,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: noti['read'] == false
                              ? Colors.teal
                              : Colors.grey.shade400,
                          child: const Icon(Icons.notifications, color: Colors.white),
                        ),
                        title: Text(
                          noti['content'] ?? '',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(noti['createdAt'] ?? ''),
                        trailing: noti['read'] == false
                            ? const Icon(Icons.circle, color: Colors.red, size: 12)
                            : null,
                        onTap: () => handleNotificationTap(noti),
                      ),
                    );
                  },
                ),
    );
  }
}
