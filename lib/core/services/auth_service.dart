import 'package:google_sign_in/google_sign_in.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

class AuthService {
  final _localAuth = LocalAuthentication();
  final _googleSignIn = GoogleSignIn(scopes: ['email']);

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.prefsUserEmail) != null;
  }

  Future<bool> authenticateWithBiometrics() async {
    try {
      final canCheck = await _localAuth.canCheckBiometrics;
      if (!canCheck) return false;
      return await _localAuth.authenticate(
        localizedReason: 'Authenticate to access FinTrack',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
    } catch (_) {
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    try {
      final account = await _googleSignIn.signIn();
      if (account == null) return false;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.prefsUserEmail, account.email);
      await prefs.setString(AppConstants.prefsUserName, account.displayName ?? 'User');
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> signInWithEmail(String email, String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefsUserEmail, email);
    await prefs.setString(AppConstants.prefsUserName, name);
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.prefsUserEmail);
    await prefs.remove(AppConstants.prefsUserName);
  }

  Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.prefsUserName);
  }
}
