import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

enum UserRole { admin, customer }

const _adminEmails = {'rizqi@gmail.com'};
const _googleServerClientId =
    '65870227774-rrtumgasmn1l2983lccue9jhr151amqg.apps.googleusercontent.com';

UserRole roleForEmail(String? email) {
  final normalizedEmail = email?.trim().toLowerCase();
  return _adminEmails.contains(normalizedEmail)
      ? UserRole.admin
      : UserRole.customer;
}

class AuthSession {
  const AuthSession({required this.role, this.displayName});

  final String? displayName;
  final UserRole role;
}

abstract interface class AuthService {
  Future<void> register({
    required String displayName,
    required String email,
    required String password,
  });

  Future<AuthSession> signIn({required String email, required String password});

  Future<AuthSession> signInWithGoogle();

  Future<void> signOut();
}

class FirebaseAuthService implements AuthService {
  FirebaseAuthService({this.auth});

  final FirebaseAuth? auth;

  FirebaseAuth get _client => auth ?? FirebaseAuth.instance;

  @override
  Future<void> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _client.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      await user?.updateDisplayName(displayName.trim());
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(_messageFor(error, isRegistration: true));
    }
  }

  @override
  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _client.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthFailure('Login gagal. Silakan coba lagi.');
      }

      final role = roleForEmail(user.email);
      return AuthSession(
        displayName: user.displayName,
        role: role,
      );
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(_messageFor(error, isRegistration: false));
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await GoogleSignIn.instance.signOut();
      await _client.signOut();
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(_messageFor(error, isRegistration: false));
    }
  }

  @override
  Future<AuthSession> signInWithGoogle() async {
    try {
      final googleSignIn = GoogleSignIn.instance;
      await googleSignIn.initialize(
        serverClientId: _googleServerClientId,
      );

      if (!googleSignIn.supportsAuthenticate()) {
        throw const AuthFailure(
          'Google Sign-In belum didukung pada perangkat ini.',
        );
      }

      await googleSignIn.signOut();
      final googleUser = await googleSignIn.authenticate();
      final idToken = googleUser.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const AuthFailure('Token Google gagal diperoleh.');
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final result = await _client.signInWithCredential(credential);
      final user = result.user;
      if (user == null) {
        throw const AuthFailure('Login Google gagal. Silakan coba lagi.');
      }

      return AuthSession(
        displayName: user.displayName ?? googleUser.displayName,
        role: roleForEmail(user.email),
      );
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        throw const AuthFailure('Login Google dibatalkan.');
      }
      final details = error.description;
      throw AuthFailure(
        details == null || details.isEmpty
            ? 'Login Google gagal (${error.code}). Periksa konfigurasi Firebase.'
            : 'Login Google gagal: $details',
      );
    } on FirebaseAuthException catch (error) {
      if (error.code == 'operation-not-allowed') {
        throw const AuthFailure(
          'Metode Google belum diaktifkan di Firebase Authentication.',
        );
      }
      throw AuthFailure(_messageFor(error, isRegistration: false));
    }
  }

  String _messageFor(
    FirebaseAuthException error, {
    required bool isRegistration,
  }) {
    switch (error.code) {
      case 'email-already-in-use':
        return 'Email ini sudah terdaftar. Silakan masuk.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'weak-password':
        return 'Password terlalu lemah. Gunakan minimal 8 karakter.';
      case 'operation-not-allowed':
        return 'Aktifkan metode Email/Password di Firebase Authentication.';
      case 'user-disabled':
        return 'Akun ini dinonaktifkan.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password salah.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti.';
      case 'network-request-failed':
        return 'Tidak dapat terhubung. Periksa koneksi internet.';
      default:
        final message = error.message;
        if (message != null && message.isNotEmpty) return message;
        return isRegistration
            ? 'Pendaftaran gagal. Silakan coba lagi.'
            : 'Login gagal. Silakan coba lagi.';
    }
  }
}

class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;
}
