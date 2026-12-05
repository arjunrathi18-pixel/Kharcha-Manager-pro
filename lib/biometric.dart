import 'package:local_auth/local_auth.dart';

// Fingerprint / face check used by the app lock and by one-tap login.
class BiometricGate {
  static final LocalAuthentication _auth = LocalAuthentication();

  static Future<bool> available() async {
    try {
      return (await _auth.isDeviceSupported()) && (await _auth.canCheckBiometrics);
    } catch (_) {
      return false;
    }
  }

  // Asks for the fingerprint. Returns true when the person is verified, and also
  // true when this phone has no fingerprint set up (nothing to check against).
  static Future<bool> confirm(String reason) async {
    try {
      if (!await available()) return true;
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(biometricOnly: true, stickyAuth: true),
      );
    } catch (_) {
      return false;
    }
  }

  // Like confirm, but false when the phone has no fingerprint (used to decide whether to show the button).
  static Future<bool> verify(String reason) async {
    try {
      if (!await available()) return false;
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(biometricOnly: true, stickyAuth: true),
      );
    } catch (_) {
      return false;
    }
  }
}
