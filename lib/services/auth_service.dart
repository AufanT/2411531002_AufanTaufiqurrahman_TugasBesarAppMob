import 'package:firebase_auth/firebase_auth.dart';

/// Error dengan pesan yang boleh langsung ditampilkan ke pengguna.
class AuthException implements Exception {
  final String message;

  const AuthException(this.message);

  @override
  String toString() => message;
}

/// Mengubah kode FirebaseAuthException menjadi pesan bahasa Indonesia.
String pesanAuth(String code) => switch (code) {
  'invalid-email' => 'Format email tidak valid.',
  // Firebase sengaja tidak membedakan email belum terdaftar dan password salah.
  'invalid-credential' ||
  'wrong-password' ||
  'user-not-found' => 'Email atau password salah.',
  'email-already-in-use' => 'Email sudah dipakai.',
  'weak-password' => 'Password terlalu lemah.',
  'network-request-failed' => 'Tidak ada koneksi internet.',
  'too-many-requests' => 'Terlalu banyak percobaan. Coba lagi nanti.',
  _ => 'Terjadi kesalahan ($code).',
};

/// Membungkus FirebaseAuth supaya halaman bisa diuji dengan versi palsu.
class AuthService {
  final FirebaseAuth _auth;

  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  /// Berisi User jika sudah login, null jika belum.
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  Future<void> register(String email, String password) => _jalankan(
    () => _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    ),
  );

  Future<void> login(String email, String password) => _jalankan(
    () => _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    ),
  );

  Future<void> logout() => _auth.signOut();

  Future<void> _jalankan(Future<Object?> Function() aksi) async {
    try {
      await aksi();
    } on FirebaseAuthException catch (e) {
      throw AuthException(pesanAuth(e.code));
    }
  }
}
