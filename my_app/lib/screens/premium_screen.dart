import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PremiumScreen extends StatelessWidget {
  const PremiumScreen({super.key});

  int generateOrderCode() {
    return DateTime.now().millisecondsSinceEpoch;
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> plans = [
      {
        'title': 'Free',
        'price': '0đ',
        'amount': 0,
        'description': 'Gói Free',
        'features': [
          'Quản lý dự án cơ bản',
          'Thông báo hệ thống',
          'Báo cáo tiến độ đơn giản',
        ],
      },
      {
        'title': 'Pro',
        'price': '99,000đ/tháng',
        'amount': 99000,
        'description': 'Nâng cấp gói Pro',
        'features': [
          'Quản lý dự án nâng cao',
          'Thông báo realtime',
          'Báo cáo chi tiết',
          'Hỗ trợ ưu tiên',
        ],
      },
      {
        'title': 'Enterprise',
        'price': '299,000đ/tháng',
        'amount': 299000,
        'description': 'Nâng cấp gói Enterprise',
        'features': [
          'Tất cả tính năng Pro',
          'Tích hợp API riêng',
          'Quản lý người dùng & role',
          'Báo cáo hệ thống đầy đủ',
        ],
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nâng cấp Premium'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 2,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: plans.length,
        itemBuilder: (context, index) {
          final plan = plans[index];
          return Card(
            elevation: 6,
            margin: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(plan['title'],
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold, color: Colors.teal)),
                  const SizedBox(height: 4),
                  Text(plan['price'],
                      style: const TextStyle(fontSize: 16, color: Colors.deepPurple)),
                  const SizedBox(height: 12),
                  ...(plan['features'] as List<String>)
                      .map((f) => Row(
                            children: [
                              const Icon(Icons.check_circle, color: Colors.green, size: 18),
                              const SizedBox(width: 6),
                              Expanded(child: Text(f)),
                            ],
                          ))
                      .toList(),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () async {
                        try {
                          final checkoutUrl = await ApiService.createPayment(
                            plan['amount'],
                            plan['description'],
                            generateOrderCode(),
                          );
                          if (context.mounted) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => PaymentWebView(url: checkoutUrl),
                              ),
                            );
                          }
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Lỗi tạo thanh toán: $e')),
                          );
                        }
                      },
                      child: const Text('Chọn gói này',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class PaymentWebView extends StatefulWidget {
  final String url;
  const PaymentWebView({super.key, required this.url});

  @override
  State<PaymentWebView> createState() => _PaymentWebViewState();
}

class _PaymentWebViewState extends State<PaymentWebView> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) => debugPrint('Bắt đầu tải: $url'),
          onPageFinished: (url) {
            debugPrint('Hoàn tất tải: $url');
            if (url.contains('payment-success')) {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Thanh toán thành công')),
              );
            }
            if (url.contains('payment-cancel')) {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Bạn đã huỷ thanh toán')),
              );
            }
          },
          onWebResourceError: (error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Lỗi WebView: ${error.description}')),
            );
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thanh toán'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: WebViewWidget(controller: _controller),
    );
  }
}
