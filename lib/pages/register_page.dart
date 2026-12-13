import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../widgets/auth_form.dart';

class RegisterPage extends StatelessWidget {
  final AuthService auth;

  const RegisterPage({super.key, required this.auth});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: AuthForm(
            tombol: 'Daftar',
            onSubmit: (email, password) async {
              await auth.register(email, password);
              // Beranda sudah terpasang di route pertama, tapi masih tertutup
              // halaman ini.
              if (context.mounted) {
                Navigator.popUntil(context, (route) => route.isFirst);
              }
            },
          ),
        ),
      ),
    );
  }
}
