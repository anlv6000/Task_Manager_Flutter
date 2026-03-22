import '../services/api_service.dart';
import 'package:flutter/material.dart';

class ReportScreen extends StatefulWidget {
  final String projectId;
  const ReportScreen({super.key, required this.projectId});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  Map<String, dynamic>? report;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchReport();
  }

  Future<void> fetchReport() async {
    final data = await ApiService.getProjectReport(widget.projectId);
    setState(() {
      report = data;
      isLoading = false;
    });
  }

  Widget _buildCard(String title, String value, IconData icon, Color color) {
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
        trailing: Text(
          value,
          style: const TextStyle(
              fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('Báo cáo tiến độ'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 2,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : report == null
              ? const Center(
                  child: Text(
                    'Không có dữ liệu báo cáo',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildCard('Tổng số task',
                        '${report!['totalTasks'] ?? 0}', Icons.list, Colors.teal),
                    _buildCard('To Do',
                        '${report!['statusCount']?['To Do'] ?? 0}', Icons.pending,
                        Colors.orange),
                    _buildCard(
                        'In Progress',
                        '${report!['statusCount']?['In Progress'] ?? 0}',
                        Icons.autorenew,
                        Colors.blue),
                    _buildCard('Done',
                        '${report!['statusCount']?['Done'] ?? 0}', Icons.check_circle,
                        Colors.green),
                    const SizedBox(height: 16),
                    _buildCard('Thành viên',
                        '${(report!['members'] as List?)?.length ?? 0}',
                        Icons.people,
                        Colors.deepPurple),
                    _buildCard('WorkUnit',
                        '${(report!['workUnits'] as List?)?.length ?? 0}',
                        Icons.work,
                        Colors.indigo),
                  ],
                ),
    );
  }
}
