import 'package:flutter/material.dart';
import 'package:quickchat_app/services/google_init.dart';
import 'services/auth_service.dart';
import 'services/api_config.dart';
import 'services/avatar_uploader.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AuthService.instance.init();
  await GoogleInit.ensureInited(
    webClientId: '953463215965-psgsb8i62tnjf6urjhjjpvc6bm7p8r2c.apps.googleusercontent.com',
    serverClientId: '953463215965-psgsb8i62tnjf6urjhjjpvc6bm7p8r2c.apps.googleusercontent.com',
  );
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QuickChat Auth',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
      home: const AuthPage(),
    );
  }
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final emailC = TextEditingController(text: 'test@example.com');
  final passC  = TextEditingController(text: 'password');
  final nameC  = TextEditingController(text: 'Tester');
  String? msg; bool loading = false;

  Future<void> _do(Future<void> Function() fn) async {
    setState(() { loading = true; msg = null; });
    try { await fn(); setState(() => msg = 'OK – API: ${ApiConfig.baseUrl}'); }
    catch (e) { setState(() => msg = 'Lỗi: $e'); }
    finally { setState(() => loading = false); }
  }

  @override
  Widget build(BuildContext ctx) {
    return Scaffold(
      appBar: AppBar(title: const Text('Auth + Google + Avatar')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          TextField(controller: emailC, decoration: const InputDecoration(labelText: 'Email')),
          const SizedBox(height: 8),
          TextField(controller: passC, decoration: const InputDecoration(labelText: 'Mật khẩu'), obscureText: true),
          const SizedBox(height: 8),
          TextField(controller: nameC, decoration: const InputDecoration(labelText: 'Tên hiển thị (đăng ký)')),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: ElevatedButton(
              onPressed: loading ? null : () => _do(() => AuthService.instance.signIn(email: emailC.text.trim(), password: passC.text)),
              child: const Text('Đăng nhập'),
            )),
            const SizedBox(width: 12),
            Expanded(child: OutlinedButton(
              onPressed: loading ? null : () => _do(() => AuthService.instance.signUp(
                email: emailC.text.trim(), password: passC.text, displayName: nameC.text.trim(),
              )),
              child: const Text('Đăng ký'),
            )),
          ]),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: loading ? null : () => _do(() => AuthService.instance.signInWithGoogleV7()),
            icon: const Icon(Icons.login),
            label: const Text('Đăng nhập Google'),
          ),
          const SizedBox(height: 8),
          if (AuthService.instance.token != null)
            OutlinedButton.icon(
              onPressed: loading ? null : () => _do(AvatarUploader.pickAndUploadAvatar),
              icon: const Icon(Icons.image),
              label: const Text('Chọn ảnh làm avatar'),
            ),
          const SizedBox(height: 12),
          if (msg != null) Text(msg!, style: TextStyle(color: msg!.startsWith('Lỗi') ? Colors.red : Colors.green)),
        ]),
      ),
    );
  }
}
