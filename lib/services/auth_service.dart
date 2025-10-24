import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_config.dart';

class AuthService {
  AuthService._();
  static final instance = AuthService._();

  String? _token;
  String? get token => _token;

  Future<void> init() async {
    final sp = await SharedPreferences.getInstance();
    _token = sp.getString('qc_token');
  }

  Future<void> signIn({required String email, required String password}) async {
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/auth/signin'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (res.statusCode != 200) {
      throw Exception('Đăng nhập thất bại: ${res.body}');
    }
    final data = jsonDecode(res.body);
    _token = data['accessToken'] as String?;
    final sp = await SharedPreferences.getInstance();
    if (_token != null) await sp.setString('qc_token', _token!);
  }

  Future<void> signOut() async {
    _token = null;
    final sp = await SharedPreferences.getInstance();
    await sp.remove('qc_token');
  }

  Map<String,String> authHeaders() => _token == null ? {} : {'Authorization':'Bearer $_token'};

  Future<Map<String,dynamic>> whoAmI() async {
    final res = await http.get(Uri.parse('${ApiConfig.baseUrl}/whoami'), headers: authHeaders());
    if (res.statusCode != 200) throw Exception('WhoAmI lỗi: ${res.statusCode}');
    return jsonDecode(res.body) as Map<String, dynamic>;
  }
}
