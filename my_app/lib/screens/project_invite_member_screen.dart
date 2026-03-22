import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ProjectInviteMemberScreen extends StatefulWidget {
  final String projectId;
  const ProjectInviteMemberScreen({super.key, required this.projectId});

  @override
  State<ProjectInviteMemberScreen> createState() =>
      _ProjectInviteMemberScreenState();
}

class _ProjectInviteMemberScreenState extends State<ProjectInviteMemberScreen> {
  final _formKey = GlobalKey<FormState>();
  String? selectedEmail;
  String role = 'Member';
  bool isLoading = false;

  void _invite() async {
    if (selectedEmail == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Chọn email thành viên')));
      return;
    }
    setState(() => isLoading = true);
    final success = await ApiService.inviteMemberByEmail(
      projectId: widget.projectId,
      email: selectedEmail!,
      role: role,
    );
    setState(() => isLoading = false);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mời thành viên thành công!')),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Mời thành viên thất bại!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('Mời thành viên'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 2,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Autocomplete<String>(
                optionsBuilder: (TextEditingValue textEditingValue) async {
                  if (textEditingValue.text.isEmpty) {
                    return const Iterable<String>.empty();
                  }
                  final users = await ApiService.searchUsers(
                    textEditingValue.text,
                    widget.projectId,
                  );
                  return users.map((u) => u['email'] as String);
                },
                onSelected: (String selection) {
                  setState(() => selectedEmail = selection);
                },
                fieldViewBuilder:
                    (context, controller, focusNode, onFieldSubmitted) {
                  return TextFormField(
                    controller: controller,
                    focusNode: focusNode,
                    decoration: InputDecoration(
                      labelText: 'Email',
                      prefixIcon: const Icon(Icons.email),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: role,
                items: const [
                  DropdownMenuItem(value: 'Admin', child: Text('Admin')),
                  DropdownMenuItem(value: 'PM', child: Text('PM')),
                  DropdownMenuItem(value: 'Member', child: Text('Member')),
                  DropdownMenuItem(value: 'Viewer', child: Text('Viewer')),
                ],
                onChanged: (value) => setState(() => role = value ?? 'Member'),
                decoration: InputDecoration(
                  labelText: 'Role',
                  prefixIcon: const Icon(Icons.security),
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
                        icon: const Icon(Icons.send, color: Colors.white),
                        label: const Text(
                          'Mời thành viên',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        onPressed: _invite,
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
      ),
    );
  }
}
