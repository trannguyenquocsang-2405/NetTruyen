import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:study_app/listhome/home.dart';
import 'package:study_app/main.dart';
import 'package:study_app/services/auth_service.dart';
import 'package:study_app/services/email_service.dart';
import 'package:study_app/utils/otp_utils.dart';

class LoginRegisterPage extends StatefulWidget {
  const LoginRegisterPage({super.key, required this.isLogin});

  final bool isLogin;

  @override
  _LoginRegisterPageState createState() => _LoginRegisterPageState();
}

class _LoginRegisterPageState extends State<LoginRegisterPage>
    with SingleTickerProviderStateMixin {
  final _authService = AuthService();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _displayNameController = TextEditingController();

  late bool isLogin;

  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;

  @override
  void initState() {
    super.initState();
    isLogin = widget.isLogin;

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _offsetAnimation = Tween<Offset>(
      begin: const Offset(0.0, 1.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutExpo));

    _controller.forward();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _displayNameController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _handleAuth() async {
    try {
      final input = _emailController.text.trim();
      final password = _passwordController.text.trim();
      final confirm = _confirmPasswordController.text.trim();
      final displayName = _displayNameController.text.trim();

      void showLoadingDialog(String message) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => AlertDialog(
            content: Row(
              children: [
                const CircularProgressIndicator(),
                const SizedBox(width: 16),
                Text(message),
              ],
            ),
          ),
        );
      }

      bool isValidEmail(String email) {
        final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
        return regex.hasMatch(email);
      }

      if (!isLogin) {
        if (password != confirm) {
          _showSnack("❌ Mật khẩu không khớp!");
          return;
        }
        if (password.length < 6) {
          _showSnack("❌ Mật khẩu phải ít nhất 6 ký tự!");
          return;
        }

        if (!isValidEmail(input)) {
          _showSnack("❌ Email không hợp lệ!");
          return;
        }

        showLoadingDialog("Đang gửi mã xác minh...");

        final otp = generateOtp();
        await EmailService.sendOtpEmail(input, otp);
        Navigator.pop(context);

        final enteredOtp = await showOtpDialog(context, otp);
        if (enteredOtp == null || enteredOtp != otp) {
          _showSnack("⚠️ Đăng ký bị hủy do sai OTP hoặc không nhập OTP.");
          return;
        }

        showLoadingDialog("Đang tạo tài khoản...");
        await _authService.signUp(input, password, displayName);
        await _authService.signOut();
        Navigator.pop(context);
        
        _showSnack("✅ Đăng ký thành công! Hãy đăng nhập.");

        setState(() {
          isLogin = true;
        });
      } else {
        showLoadingDialog("Đang đăng nhập...");

        if (!isValidEmail(input)) {
          Navigator.pop(context);
          _showSnack("❌ Email không hợp lệ!");
          return;
        }

        await _authService.signIn(input, password);
        Navigator.pop(context);
        _showSnack("🎉 Đăng nhập thành công!");

        if (context.mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const MainScreen()),
          );
        }
      }
    } catch (e) {
      Navigator.pop(context);
      _showSnack("❌ Lỗi: $e");
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(seconds: 2)),
    );
  }

  void _toggleAuthMode() {
    setState(() => isLogin = !isLogin);
  }

  void _triggerExitToWelcome() {
    _controller.reverse().then((_) {
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/welcome');
      }
    });
  }

  Widget buildForm() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          color: Colors.white.withOpacity(0.2),
          elevation: 10,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 80),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isLogin ? 'Đăng Nhập' : 'Đăng Ký',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                if (!isLogin)
                  TextField(
                    controller: _displayNameController,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    decoration: inputDecoration('Tên người dùng', Icons.person),
                  ),
                const SizedBox(height: 16),
                TextField(
                  controller: _emailController,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  decoration: inputDecoration('Email', Icons.email),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  decoration: inputDecoration('Mật khẩu', Icons.lock),
                ),
                if (!isLogin) ...[
                  const SizedBox(height: 16),
                  TextField(
                    controller: _confirmPasswordController,
                    obscureText: true,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    decoration:
                        inputDecoration('Xác nhận mật khẩu', Icons.lock),
                  ),
                ],
                const SizedBox(height: 16),
                TextButton(
                  onPressed: _toggleAuthMode,
                  child: Text(
                    isLogin
                        ? 'Bạn chưa có tài khoản? Đăng ký'
                        : 'Bạn đã có tài khoản? Đăng nhập',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
                const SizedBox(height: 10)
              ],
            ),
          ),
        ),
        Positioned(
          bottom: 20,
          child: ElevatedButton(
            onPressed: _handleAuth,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white.withOpacity(0.5),
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: Colors.white),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
            ),
            child: Text(
              isLogin ? 'Đăng Nhập' : 'Đăng Ký',
              style: const TextStyle(color: Colors.white, fontSize: 18),
            ),
          ),
        ),
      ],
    );
  }

  InputDecoration inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white),
      prefixIcon: Icon(icon, color: Colors.white),
      enabledBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.white),
      ),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.white, width: 2),
      ),
      border: const OutlineInputBorder(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SizedBox.expand(
            child: Image.asset(
              'assets/images/vuon.jpeg',
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.2),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
                child: Container(color: Colors.black.withOpacity(0)),
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: buildForm(),
            ),
          )
        ],
      ),
    );
  }
}
