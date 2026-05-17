import 'dart:io'; // 1. Thêm dòng import này
import 'package:flutter/material.dart';
import 'package:user_management/accounts/login.dart';

// 2. Thêm class này để cho phép gọi API tới localhost HTTPS
class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
  }
}

void main() {
  // 3. Kích hoạt class vượt rào SSL trước khi khởi chạy App
  HttpOverrides.global = MyHttpOverrides();
  
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LoginPage(),
    );
  }
}