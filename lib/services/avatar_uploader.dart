import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'auth_service.dart';

class AvatarUploader {
  static Future<void> pickAndUploadAvatar() async {
    final x = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 90);
    if (x == null) return;
    final file = File(x.path);

    // xin signature
    final sigRes = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/uploads/signature'),
      headers: AuthService.instance.authHeaders(),
    );
    if (sigRes.statusCode != 200) throw Exception('Không lấy được signature');
    final sig = jsonDecode(sigRes.body);

    // upload trực tiếp Cloudinary
    final uri = Uri.parse('https://api.cloudinary.com/v1_1/${sig['cloudName']}/image/upload');
    final req = http.MultipartRequest('POST', uri)
      ..fields['api_key'] = sig['apiKey']
      ..fields['timestamp'] = sig['timestamp'].toString()
      ..fields['signature'] = sig['signature']
      ..fields['folder'] = sig['folder']
      ..files.add(await http.MultipartFile.fromPath('file', file.path));
    final resp = await http.Response.fromStream(await req.send());
    if (resp.statusCode != 200) throw Exception('Upload lỗi: ${resp.body}');
    final up = jsonDecode(resp.body);

    // lưu DB + gán avatar
    final save = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/uploads/me/avatar'),
      headers: {...AuthService.instance.authHeaders(), 'Content-Type': 'application/json'},
      body: jsonEncode({
        'public_id': up['public_id'],
        'secure_url': up['secure_url'],
        'bytes': up['bytes'],
        'width': up['width'],
        'height': up['height'],
        'format': up['format'],
        'resource_type': up['resource_type'],
      }),
    );
    if (save.statusCode != 200) throw Exception('Lưu avatar lỗi: ${save.body}');
  }
}
