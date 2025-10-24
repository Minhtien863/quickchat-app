import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_sign_in/google_sign_in.dart';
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

  Future<void> signUp({required String email, required String password, required String displayName}) async {
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/auth/signup'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password, 'displayName': displayName}),
    );
    if (res.statusCode != 200) throw Exception('Đăng ký thất bại: ${res.body}');
    final data = jsonDecode(res.body);
    await _saveToken(data['accessToken'] as String?);
  }

  Future<void> signIn({required String email, required String password}) async {
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/auth/signin'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (res.statusCode != 200) throw Exception('Đăng nhập thất bại: ${res.body}');
    final data = jsonDecode(res.body);
    await _saveToken(data['accessToken'] as String?);
  }

  Future<void> _saveToken(String? t) async {
    if (t == null) throw Exception('Thiếu accessToken');
    _token = t;
    final sp = await SharedPreferences.getInstance();
    await sp.setString('qc_token', t);
  }

  Future<void> signInWithGoogleV7() async {
    // Optional: kiểm tra platform có hỗ trợ authenticate()
    if (!GoogleSignIn.instance.supportsAuthenticate()) {
      throw Exception('Nền tảng này không hỗ trợ authenticate() trực tiếp.');
    }

    // 1) Đăng nhập, lấy account (v7 trả về GoogleSignInAccount)
    final account = await GoogleSignIn.instance.authenticate();

    // 2) Xin server auth code từ account đã đăng nhập
    //    (cần initialize trước với serverClientId là Web Client ID)
    final server = await account.authorizationClient.authorizeServer(const []);
    final serverAuthCode = server?.serverAuthCode;
    if (serverAuthCode == null) {
      throw Exception('Không lấy được serverAuthCode. Kiểm tra serverClientId khi initialize().');
    }

    // 3) Gửi code lên backend để đổi token/id_token -> JWT của app
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/auth/google/server-code'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'serverAuthCode': serverAuthCode}),
    );
    if (res.statusCode != 200) {
      throw Exception('Google sign-in thất bại: ${res.body}');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final token = data['accessToken'] as String?;
    if (token == null) throw Exception('Thiếu accessToken từ server');

    await _saveToken(token);
  }

  Map<String,String> authHeaders() => _token == null ? {} : {'Authorization': 'Bearer $_token'};
}
