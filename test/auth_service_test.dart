import 'package:flutter_test/flutter_test.dart';
import 'package:tontonin_2011/services/auth_service.dart';

void main() {
  test('pesanAuth menerjemahkan kode FirebaseAuth', () {
    expect(pesanAuth('invalid-credential'), 'Email atau password salah.');
    expect(pesanAuth('email-already-in-use'), 'Email sudah dipakai.');
    expect(pesanAuth('network-request-failed'), 'Tidak ada koneksi internet.');
  });
}
