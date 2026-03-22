import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static Future<bool> addComment(String taskId, String content) async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl/tasks/$taskId/comment');
    final res = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'content': content}),
    );
    return res.statusCode == 201;
  }

  static Future<bool> addAttachment(
    String taskId,
    String fileUrl,
    String fileName,
  ) async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl/tasks/$taskId/attachment');
    final res = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'fileUrl': fileUrl, 'fileName': fileName}),
    );
    return res.statusCode == 201;
  }

  static Future<bool> logWork(String taskId, Map<String, dynamic> body) async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl/tasks/$taskId/logwork');
    final res = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );
    return res.statusCode == 201 || res.statusCode == 200;
  }

  static Future<bool> updateTaskStatus(String taskId, String status) async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl/tasks/$taskId/status');
    final res = await http.put(
      url,
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'status': status}),
    );
    return res.statusCode == 200;
  }

  static Future<List<dynamic>> getNotifications() async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl/notifications');
    final res = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    }
    return [];
  }

  static Future<bool> acceptInvite(
    String projectId,
    String notificationId,
  ) async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl/projects/$projectId/accept-invite');
    final res = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'notificationId': notificationId}),
    );
    return res.statusCode == 200;
  }

  static Future<bool> markAsRead(String id) async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl/notifications/$id/read');
    final res = await http.put(
      url,
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    return res.statusCode == 200;
  }

  static Future<Map<String, dynamic>?> getProjectReport(
    String projectId,
  ) async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl/reports/$projectId');
    final res = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    if (res.statusCode == 200) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }
    return null;
  }

  static Future<bool> inviteMember({
    required String projectId,
    required String userId,
    required String role,
  }) async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl/projects/$projectId/members');
    final res = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'userId': userId, 'role': role}),
    );
    return res.statusCode == 200;
  }

  static Future<List<Map<String, dynamic>>> searchUsers(
    String query,
    String projectId,
  ) async {
    final token = await getToken();
    final url = Uri.parse(
      '$baseUrl/users/search?q=$query&projectId=$projectId',
    );
    final res = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );

    if (res.statusCode == 200) {
      final List<dynamic> data = jsonDecode(res.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      return [];
    }
  }

  // Mời thành viên bằng email
  static Future<bool> inviteMemberByEmail({
    required String projectId,
    required String email,
    required String role,
  }) async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl/projects/$projectId/invite');
    final res = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode({"email": email, "role": role}),
    );
    return res.statusCode == 200;
  }

  static Future<Map<String, dynamic>?> getTaskDetail(String taskId) async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl/tasks/$taskId');
    final res = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    if (res.statusCode == 200) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }
    return null;
  }

  static Future<List<Map<String, dynamic>>> getProjectMembers(
    String projectId,
  ) async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl/projects/$projectId/members');
    final res = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    if (res.statusCode == 200) {
      final List<dynamic> data = jsonDecode(res.body);
      return data.cast<Map<String, dynamic>>();
    }
    return [];
  }

  static Future<bool> assignTask(String taskId, String assigneeId) async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl/tasks/$taskId/assign');
    final res = await http.put(
      url,
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode({"assignee": assigneeId}),
    );
    return res.statusCode == 200;
  }

  static Future<bool> createTask({
    required String projectId,
    required String title,
    String? description,
    String? priority,
    required String deadline,
    String? assignee,
  }) async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl/tasks');
    final res = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'projectId': projectId,
        'title': title,
        'description': description ?? '',
        'priority': priority ?? 'medium',
        'deadline': deadline,
        'assignee': ?assignee,
      }),
    );
    return res.statusCode == 201;
  }

  static Future<List<dynamic>> getTasks(String projectId) async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl/tasks?projectId=$projectId');
    final res = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    if (res.statusCode == 200) {
      return jsonDecode(res.body) as List<dynamic>;
    }
    return [];
  }

  static Future<Map<String, dynamic>?> getProjectDetail(
    String projectId,
  ) async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl/projects');
    final res = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    if (res.statusCode == 200) {
      final projects = jsonDecode(res.body) as List<dynamic>;
      return projects.firstWhere(
        (p) => p['_id'] == projectId,
        orElse: () => null,
      );
    }
    return null;
  }

  static Future<List<dynamic>> getComments(String taskId) async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl/tasks/$taskId/comments');
    final res = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    if (res.statusCode == 200) {
      return jsonDecode(res.body) as List<dynamic>;
    }
    return [];
  }

  static Future<Map<String, dynamic>?> getProfile() async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl/auth/me');
    final res = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    if (res.statusCode == 200) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }
    return null;
  }

  static Future<bool> createProject(
    String name,
    String description,
    String deadline,
    String methodology,
  ) async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl/projects');
    final res = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'name': name,
        'description': description,
        'deadline': deadline,
        'methodology': methodology,
      }),
    );
    return res.statusCode == 201;
  }

 static const String baseUrl = 'https://ctechlab-e.io.vn/api2/api';

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt_token', token);
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
  }

  static Future<Map<String, dynamic>?> login(
    String email,
    String password,
  ) async {
    final url = Uri.parse('$baseUrl/auth/login');
    final res = await http.post(
      url,
      body: jsonEncode({'email': email, 'password': password}),
      headers: {'Content-Type': 'application/json'},
    );
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      await saveToken(data['token']);
      return data['user'];
    }
    return null;
  }

  static Future<bool> register(String email, String password) async {
    final url = Uri.parse('$baseUrl/auth/register');
    final res = await http.post(
      url,
      body: jsonEncode({'email': email, 'password': password}),
      headers: {'Content-Type': 'application/json'},
    );
    return res.statusCode == 201;
  }

  static Future<List<dynamic>> getProjects() async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl/projects');
    final res = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    if (res.statusCode == 200) {
      return jsonDecode(res.body) as List<dynamic>;
    }
    return [];
  }

  static Future<String> createPayment(
    int amount,
    String description,
    int orderCode,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/payment/create'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'amount': amount,
        'description': description,
        'orderCode': orderCode,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      // Kiểm tra cấu trúc JSON thực tế
      if (data != null &&
          data['data'] != null &&
          data['data']['checkoutUrl'] != null) {
        return data['data']['checkoutUrl'];
      } else if (data != null && data['checkoutUrl'] != null) {
        // Trường hợp backend trả về checkoutUrl ở root
        return data['checkoutUrl'];
      } else {
        throw Exception('Không tìm thấy checkoutUrl trong phản hồi: $data');
      }
    } else {
      throw Exception('Failed to create payment: ${response.statusCode}');
    }
  }
}
