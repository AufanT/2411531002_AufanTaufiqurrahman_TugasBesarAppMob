import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/media.dart';
import '../services/auth_service.dart';

/// Profil: akun yang login, identitas pemilik, atribusi TMDB, dan Keluar.
class SettingsPage extends StatelessWidget {
  final AuthService auth;
  final User user;

  const SettingsPage({super.key, required this.auth, required this.user});

  @override
  Widget build(BuildContext context) {
    // Akun email/password tidak punya foto, jadi dipakai huruf awal email.
    final email = user.email ?? '';
    // Firebase memberi waktu UTC, ditampilkan menurut zona waktu HP.
    final dibuat = user.metadata.creationTime?.toLocal();
    final terakhirLogin = user.metadata.lastSignInTime?.toLocal();

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        children: [
          const SizedBox(height: 16),
          Center(
            child: CircleAvatar(
              radius: 40,
              child: Text(
                email.isEmpty ? '?' : email[0].toUpperCase(),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            email,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          ListTile(
            title: const Text('Akun dibuat'),
            subtitle: Text(teksTanggal(dibuat)),
          ),
          ListTile(
            title: const Text('Terakhir login'),
            subtitle: Text(teksTanggal(terakhirLogin)),
          ),
          const Divider(),
          const ListTile(
            title: Text('Aplikasi'),
            subtitle: Text('Tontonin 2011'),
          ),
          const ListTile(
            title: Text('Nama proyek'),
            subtitle: Text('tontonin_2011'),
          ),
          const ListTile(
            title: Text('applicationId'),
            subtitle: Text('dev.appmob.zicstor.tontonin_2011'),
          ),
          const ListTile(
            title: Text('Pemilik'),
            subtitle: Text('Aufan Taufiqurrahman'),
          ),
          const ListTile(title: Text('NIM'), subtitle: Text('2411532011')),
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Image.asset(
                'assets/images/tmdb-logo.png',
                width: 160,
                semanticLabel: 'Logo TMDB',
              ),
            ),
          ),
          const ListTile(
            title: Text('Sumber data: TMDB'),
            subtitle: Text(
              'This product uses the TMDB API but is not endorsed or '
              'certified by TMDB.',
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Keluar'),
            // StreamBuilder di main.dart yang mengganti halaman ke login.
            onTap: auth.logout,
          ),
        ],
      ),
    );
  }
}
