import 'project_invite_member_screen.dart';
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ProjectMemberScreen extends StatefulWidget {
  final String projectId;
  const ProjectMemberScreen({super.key, required this.projectId});

  @override
  State<ProjectMemberScreen> createState() => _ProjectMemberScreenState();
}

class _ProjectMemberScreenState extends State<ProjectMemberScreen> {
  List<dynamic> members = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchMembers();
  }

  Future<void> fetchMembers() async {
    final data = await ApiService.getProjectMembers(widget.projectId);
    setState(() {
      members = data;
      isLoading = false;
    });
  }

  void _navigateToInvite() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ProjectInviteMemberScreen(projectId: widget.projectId),
      ),
    );
    if (result == true && mounted) {
      fetchMembers();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('Thành viên dự án'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 2,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add, color: Colors.teal),
            onPressed: _navigateToInvite,
            tooltip: 'Mời thành viên',
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : members.isEmpty
              ? const Center(
                  child: Text(
                    'Không có thành viên nào',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: members.length,
                  itemBuilder: (context, index) {
                    final member = members[index];
                    return Card(
                      elevation: 6,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.indigo.shade100,
                          child: const Icon(Icons.person, color: Colors.indigo),
                        ),
                        title: Text(
                          member['userId']?['email'] ?? '',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        subtitle: Text(
                          'Role: ${member['role'] ?? ''}',
                          style: const TextStyle(color: Colors.black54),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
