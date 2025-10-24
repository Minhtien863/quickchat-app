import 'package:flutter/material.dart';
import 'services/auth_service.dart';
import 'services/api_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AuthService.instance.init();
  runApp(const QuickChatApp());
}

class QuickChatApp extends StatelessWidget {
  const QuickChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QuickChat',
      theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
      home: const LoginScreen(),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailC = TextEditingController(text: 'test@example.com');
  final passC  = TextEditingController(text: 'password');
  String? result;
  bool loading = false;

  Future<void> _login() async {
    setState(() { loading = true; result = null; });
    try {
      await AuthService.instance.signIn(email: emailC.text.trim(), password: passC.text);
      final who = await AuthService.instance.whoAmI();
      setState(() => result = 'Đăng nhập OK\n$who\n\nAPI: ${ApiConfig.baseUrl}');
    } catch (e) {
      setState(() => result = 'Lỗi: $e');
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext ctx) {
    return Scaffold(
      appBar: AppBar(title: const Text('QuickChat – Đăng nhập')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          TextField(controller: emailC, decoration: const InputDecoration(labelText: 'Email')),
          const SizedBox(height: 8),
          TextField(controller: passC, decoration: const InputDecoration(labelText: 'Mật khẩu'), obscureText: true),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: loading ? null : _login, child: loading ? const CircularProgressIndicator() : const Text('Đăng nhập')),
          const SizedBox(height: 16),
          if (result != null) Expanded(child: SingleChildScrollView(child: Text(result!))),
        ]),
      ),
    );
  }
}
