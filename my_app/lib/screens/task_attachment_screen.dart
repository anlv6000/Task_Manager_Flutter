import 'package:flutter/material.dart';
import '../services/api_service.dart';

class TaskAttachmentScreen extends StatefulWidget {
  final String taskId;
  const TaskAttachmentScreen({super.key, required this.taskId});

  @override
  State<TaskAttachmentScreen> createState() => _TaskAttachmentScreenState();
}

class _TaskAttachmentScreenState extends State<TaskAttachmentScreen> {
  final _formKey = GlobalKey<FormState>();
  String fileUrl = '';
  String fileName = '';
  bool isLoading = false;

  void _addAttachment() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => isLoading = true);
    final success =
        await ApiService.addAttachment(widget.taskId, fileUrl, fileName);
    setState(() => isLoading = false);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đính kèm file thành công!')),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đính kèm file thất bại!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('Đính kèm file'),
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
              TextFormField(
                decoration: InputDecoration(
                  labelText: 'Link file (URL)',
                  prefixIcon: const Icon(Icons.link),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) => value!.isEmpty ? 'Nhập link file' : null,
                onChanged: (value) => fileUrl = value,
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: InputDecoration(
                  labelText: 'Tên file',
                  prefixIcon: const Icon(Icons.insert_drive_file),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) => value!.isEmpty ? 'Nhập tên file' : null,
                onChanged: (value) => fileName = value,
              ),
              const SizedBox(height: 24),
              isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.attach_file, color: Colors.white),
                        label: const Text(
                          'Gửi',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        onPressed: _addAttachment,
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
