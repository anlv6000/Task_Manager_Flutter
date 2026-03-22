import 'package:flutter/material.dart';
import '../services/api_service.dart';

class TaskDetailScreen extends StatefulWidget {
  final String taskId;
  const TaskDetailScreen({super.key, required this.taskId});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  Map<String, dynamic>? task;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchDetail();
  }

  Future<void> fetchDetail() async {
    final data = await ApiService.getTaskDetail(widget.taskId);
    setState(() {
      task = data;
      isLoading = false;
    });
  }

  Widget _buildInfoCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 6,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.2),
          child: Icon(icon, color: color),
        ),
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
        subtitle: Text(value.isNotEmpty ? value : '—'),
      ),
    );
  }

  Widget _buildActionButton(String text, IconData icon, String route) {
    return ElevatedButton.icon(
      icon: Icon(icon, color: Colors.white),
      label: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
      onPressed: () async {
        await Navigator.pushNamed(context, route, arguments: task!['_id']);
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.teal,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('Chi tiết Task'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 2,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : task == null
              ? const Center(
                  child: Text(
                    'Không tìm thấy task',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildInfoCard('Tên task', task!['title'] ?? '',
                        Icons.title, Colors.teal),
                    _buildInfoCard('Mô tả', task!['description'] ?? '',
                        Icons.description, Colors.deepPurple),
                    _buildInfoCard('Trạng thái', task!['status'] ?? '',
                        Icons.sync, Colors.orange),
                    _buildInfoCard('Deadline', task!['deadline'] ?? '',
                        Icons.calendar_today, Colors.red),
                    _buildInfoCard('Assignee',
                        task!['assignee']?['email'] ?? '', Icons.person, Colors.blue),
                    const SizedBox(height: 24),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _buildActionButton('Bình luận', Icons.comment, '/task_comment'),
                        _buildActionButton('Đính kèm', Icons.attach_file, '/task_attachment'),
                        _buildActionButton('Log Work', Icons.timer, '/task_logwork'),
                        _buildActionButton('Trạng thái', Icons.sync, '/task_status'),
                        _buildActionButton('Phân công', Icons.person_add, '/task_assign'),
                      ],
                    ),
                  ],
                ),
    );
  }
}
