import 'package:flutter/material.dart';
import 'project_member_screen.dart';
import '../services/api_service.dart';
import 'task_list_screen.dart';
import 'report_screen.dart';

class ProjectDetailScreen extends StatefulWidget {
  final String projectId;
  const ProjectDetailScreen({super.key, required this.projectId});

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  Map<String, dynamic>? project;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchDetail();
  }

  Future<void> fetchDetail() async {
    final data = await ApiService.getProjectDetail(widget.projectId);
    setState(() {
      project = data;
      isLoading = false;
    });
  }

  Widget _buildButton(String text, VoidCallback onPressed, IconData icon) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        icon: Icon(icon, color: Colors.white),
        label: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.teal,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('Chi tiết dự án'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 2,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : project == null
              ? const Center(
                  child: Text(
                    'Không tìm thấy dự án',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: const Icon(Icons.title, color: Colors.teal),
                        title: const Text('Tên dự án'),
                        subtitle: Text(project!['name'] ?? ''),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: const Icon(Icons.description, color: Colors.deepPurple),
                        title: const Text('Mô tả'),
                        subtitle: Text(project!['description'] ?? ''),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: const Icon(Icons.calendar_today, color: Colors.orange),
                        title: const Text('Deadline'),
                        subtitle: Text(project!['deadline'] ?? ''),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildButton('Quản lý thành viên', () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ProjectMemberScreen(projectId: widget.projectId),
                        ),
                      );
                    }, Icons.people),
                    const SizedBox(height: 12),
                    _buildButton('Quản lý task', () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              TaskListScreen(projectId: widget.projectId),
                        ),
                      );
                    }, Icons.task),
                    const SizedBox(height: 12),
                    _buildButton('Báo cáo tiến độ', () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ReportScreen(projectId: widget.projectId),
                        ),
                      );
                    }, Icons.bar_chart),
                  ],
                ),
    );
  }
}
