import 'package:google_sign_in/google_sign_in.dart';

class GoogleInit {
  static bool _inited = false;

  static Future<void> ensureInited({
    required String webClientId,
    String? serverClientId, // có thể để giống webClientId
  }) async {
    if (_inited) return;
    await GoogleSignIn.instance.initialize(
      clientId: webClientId,
      serverClientId: serverClientId ?? webClientId,
    );

    // Tuỳ chọn: thử silent
    GoogleSignIn.instance.attemptLightweightAuthentication();
    _inited = true;
  }
}
