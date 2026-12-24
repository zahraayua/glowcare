import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';

/// Pembungkus Firebase Authentication (register, login, logout).
class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static UserModel _toUser(User user) {
    final name = user.displayName;
    return UserModel(
      fullName: (name != null && name.trim().isNotEmpty)
          ? name
          : (user.email ?? 'Pengguna'),
      email: user.email ?? '',
      username: user.uid,
    );
  }

  /// Membuat akun baru lalu menyimpan nama lengkap di profil Firebase.
  static Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await cred.user?.updateDisplayName(name);
    // Setelah daftar, pengguna diminta login lagi (sesuai alur aplikasi).
    await _auth.signOut();
  }

  static Future<UserModel> login(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _toUser(cred.user!);
  }

  static Future<void> logout() => _auth.signOut();

  /// Mengubah kode error Firebase menjadi pesan yang mudah dibaca.
  static String errorMessage(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'email-already-in-use':
          return 'Email sudah terdaftar';
        case 'invalid-email':
          return 'Format email tidak valid';
        case 'weak-password':
          return 'Password terlalu lemah (minimal 6 karakter)';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Email atau password salah';
        case 'too-many-requests':
          return 'Terlalu banyak percobaan, coba lagi nanti';
        case 'network-request-failed':
          return 'Tidak ada koneksi internet';
        case 'operation-not-allowed':
          return 'Login Email/Password belum diaktifkan di Firebase Console';
        default:
          return 'Terjadi kesalahan (${error.code})';
      }
    }
    return 'Terjadi kesalahan: $error';
  }
}