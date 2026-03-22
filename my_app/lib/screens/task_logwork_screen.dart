import 'package:flutter/material.dart';
import '../services/api_service.dart';

class TaskLogWorkScreen extends StatefulWidget {
  final String taskId;
  const TaskLogWorkScreen({super.key, required this.taskId});

  @override
  State<TaskLogWorkScreen> createState() => _TaskLogWorkScreenState();
}

class _TaskLogWorkScreenState extends State<TaskLogWorkScreen> {
  final _formKey = GlobalKey<FormState>();
  String description = '';
  double hours = 0;
  bool isLoading = false;
  bool isLoadingLogs = true;
  List<dynamic> workLogs = [];
  double totalHours = 0;

  @override
  void initState() {
    super.initState();
    fetchLogs();
  }

  Future<void> fetchLogs() async {
    final data = await ApiService.getTaskDetail(widget.taskId);
    final logs = (data != null) ? (data['workLogs'] as List<dynamic>? ?? []) : [];

    setState(() {
      workLogs = logs;
      totalHours = workLogs.fold<double>(0, (sum, log) {
        final hoursVal = (log is Map && log['hours'] is num)
            ? (log['hours'] as num).toDouble()
            : 0.0;
        return sum + hoursVal;
      });
      isLoadingLogs = false;
    });
  }

  void _logWork() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => isLoading = true);

    final success = await ApiService.logWork(widget.taskId, {
      "hours": hours,
      "description": description,
    });

    setState(() => isLoading = false);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Log work thành công!')),
      );
      fetchLogs();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Log work thất bại!')),
      );
    }
  }

  Widget _buildLogCard(Map<String, dynamic> log) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.teal.shade100,
          child: const Icon(Icons.access_time, color: Colors.teal),
        ),
        title: Text('${log['hours'] ?? 0} giờ',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(log['description'] ?? ''),
        trailing: Text(
          log['createdAt'] != null
              ? log['createdAt'].toString().substring(0, 10)
              : '',
          style: const TextStyle(color: Colors.black54),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('Log Work'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 2,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            if (!isLoadingLogs)
              Text(
                'Tổng số giờ đã log: $totalHours',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colors.teal,
                ),
              ),
            const SizedBox(height: 16),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    decoration: InputDecoration(
                      labelText: 'Số giờ làm việc',
                      prefixIcon: const Icon(Icons.timer),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Nhập số giờ' : null,
                    onChanged: (value) => hours = double.tryParse(value) ?? 0,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    decoration: InputDecoration(
                      labelText: 'Nội dung log work',
                      prefixIcon: const Icon(Icons.edit),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (value) =>
                        value == null || value.isEmpty ? 'Nhập nội dung' : null,
                    onChanged: (value) => description = value,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 20),
                  isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.save, color: Colors.white),
                            label: const Text(
                              'Gửi',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                            onPressed: _logWork,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: isLoadingLogs
                  ? const Center(child: CircularProgressIndicator())
                  : workLogs.isEmpty
                      ? const Center(
                          child: Text(
                            'Chưa có log work nào',
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        )
                      : ListView.builder(
                          itemCount: workLogs.length,
                          itemBuilder: (context, index) {
                            final log =
                                (workLogs[index] as Map<String, dynamic>? ?? {});
                            return _buildLogCard(log);
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
