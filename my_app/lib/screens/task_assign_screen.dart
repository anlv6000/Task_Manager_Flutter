import 'package:flutter/material.dart';
import '../services/api_service.dart';

class TaskAssignScreen extends StatefulWidget {
  final String taskId;
  const TaskAssignScreen({super.key, required this.taskId});

  @override
  State<TaskAssignScreen> createState() => _TaskAssignScreenState();
}

class _TaskAssignScreenState extends State<TaskAssignScreen> {
  String? selectedUserId;
  bool isLoading = false;
  List<Map<String, dynamic>> members = [];

  @override
  void initState() {
    super.initState();
    _fetchMembers();
  }

  Future<void> _fetchMembers() async {
    final detail = await ApiService.getTaskDetail(widget.taskId);
    if (detail == null) return;

    final project = detail['projectId'];
    String? projectId;
    if (project is Map<String, dynamic>) {
      projectId = project['_id']?.toString();
    } else {
      projectId = project?.toString();
    }

    if (projectId == null || projectId.isEmpty) {
      debugPrint('⚠️ projectId is null hoặc empty, không gọi API');
      return;
    }

    final data = await ApiService.getProjectMembers(projectId);
    setState(() => members = List<Map<String, dynamic>>.from(data));
  }

  void _assign() async {
    if (selectedUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chọn thành viên để phân công')),
      );
      return;
    }
    setState(() => isLoading = true);
    final success = await ApiService.assignTask(widget.taskId, selectedUserId!);
    setState(() => isLoading = false);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Phân công thành công!')),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Phân công thất bại!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('Phân công Task'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 2,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: members.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<String>(
                    value: selectedUserId,
                    items: members.map((m) {
                      String userId;
                      String email;

                      if (m['userId'] is Map<String, dynamic>) {
                        final user = Map<String, dynamic>.from(m['userId']);
                        userId = user['_id']?.toString() ?? '';
                        email = user['email']?.toString() ?? '';
                      } else {
                        userId = m['userId']?.toString() ?? '';
                        email = m['email']?.toString() ?? '';
                      }

                      return DropdownMenuItem<String>(
                        value: userId,
                        child: Text(email.isNotEmpty ? email : userId),
                      );
                    }).toList(),
                    onChanged: (value) => setState(() => selectedUserId = value),
                    decoration: InputDecoration(
                      labelText: 'Chọn thành viên',
                      prefixIcon: const Icon(Icons.people),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.person_add, color: Colors.white),
                            label: const Text(
                              'Phân công',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                            onPressed: _assign,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                ],
              ),
      ),
    );
  }
}
