import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';
import 'package:webview_flutter_web/webview_flutter_web.dart';
import 'package:flutter/foundation.dart' show kIsWeb; // Thêm dòng này để kiểm tra Web

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late final WebViewController controller;

  @override
  void initState() {
    super.initState();

    // Đăng ký cho môi trường Web
    if (kIsWeb && WebViewPlatform.instance == null) {
      WebViewPlatform.instance = WebWebViewPlatform();
    }

    controller = WebViewController();

    // CHỈ gọi setJavaScriptMode nếu KHÔNG phải là Web
    if (!kIsWeb) {
      controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    }

    controller.loadRequest(Uri.parse('https://sandbox.vnpayment.vn/paymentv2/vpcpay.html'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thanh toán Premium'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: WebViewWidget(controller: controller),
    );
  }
}