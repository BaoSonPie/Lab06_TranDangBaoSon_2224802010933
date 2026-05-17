import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:user_management/accounts/register.dart';
import 'package:user_management/admin_area/admin_main_page.dart';
import 'package:user_management/constants/api_endpoints.dart';
import 'package:user_management/constants/token_handler.dart';
import 'package:user_management/models/login_model.dart';
import 'package:user_management/other_roles/unknown_roles.dart';
import 'package:user_management/shared/error_dialog.dart';
import 'package:user_management/shared/submit_button.dart';
import 'package:user_management/shared/text_fields.dart';
import 'package:http/http.dart' as http;
import 'package:user_management/users_area/users_main_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void submitForm() async {
    if (_formKey.currentState!.validate()) {
      final loginData = LoginModel(
        email: _emailController.text.trim(), // Thêm trim() để xóa khoảng trắng thừa
        password: _passwordController.text.trim(),
      );

      try {
        var result = await http.post(
          Uri.parse(ApiEndpoints.login),
          headers: {
            'Content-Type': 'application/json; charset=UTF-8',
            'Accept': 'application/json', // THÊM DÒNG NÀY
          },
          body: jsonEncode(loginData.toJson()),
        );

        // THÀNH CÔNG (Mã 200 - 299)
        if (result.statusCode >= 200 && result.statusCode <= 299) {
          if (result.body.isNotEmpty) {
            final jsonData = json.decode(result.body);
            final token = jsonData['token'];

            TokenHandler().addToken(token);

            final decodedToken = JwtDecoder.decode(TokenHandler().getToken());

            String? role = decodedToken[
                'http://schemas.microsoft.com/ws/2008/06/identity/claims/role'];

            if (!mounted) return;

            if (role == "Admin") {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const AdminMainPage()),
                (Route<dynamic> route) => false,
              );
            } else if (role == "User") {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const UsersMainPage()),
                (Route<dynamic> route) => false,
              );
            } else {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const UnknownRoles(),
                ),
              );
            }
          }
        } 
        // THẤT BẠI (Sai pass, sai email, lỗi server...)
        else {
          if (!mounted) return;

          // Kiểm tra xem body có rỗng không trước khi decode
          if (result.body.isNotEmpty) {
            try {
              var errorData = jsonDecode(result.body);
              int statusCode = errorData['status'] ?? result.statusCode;
              String title = errorData['title'] ?? 'Lỗi không xác định';

              errorDialog(
                context: context,
                statusCode: statusCode,
                description: title,
                color: Colors.red, // Đổi sang màu đỏ cho lỗi
              );
            } catch (e) {
              // Nếu body không phải JSON (ví dụ HTML), show lỗi chung chung
              errorDialog(
                context: context,
                statusCode: result.statusCode,
                description: "Lỗi cấu trúc dữ liệu từ server.",
                color: Colors.red,
              );
            }
          } else {
            // Nếu body rỗng (thường là 401 Unauthorized)
            errorDialog(
              context: context,
              statusCode: result.statusCode,
              description: result.statusCode == 401 ? "Sai email hoặc mật khẩu." : "Lỗi server không xác định.",
              color: Colors.red,
            );
          }
        }
      } catch (e) {
         // Bắt lỗi sập mạng, không kết nối được server
         if (!mounted) return;
         ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi kết nối: $e')),
        );
      }
    } else {
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Login",
              style: TextStyle(
                fontSize: 36,
                color: Color.fromRGBO(56, 56, 56, .9),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 50),
            Form(
              key: _formKey,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    emailTextField(emailController: _emailController),
                    const SizedBox(height: 10),
                    passwordTextField(passwordController: _passwordController),
                    const SizedBox(height: 10),
                    submitButton(
                      context: context,
                      backgroundColor: Colors.green,
                      textColor: Colors.white,
                      title: "Login",
                      method: submitForm,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text.rich(
              TextSpan(
                text: "Don't have an account? ",
                style: const TextStyle(color: Colors.black87),
                children: [
                  TextSpan(
                    text: "Register Here",
                    style: const TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const RegisterPage(),
                          ),
                        );
                      },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
