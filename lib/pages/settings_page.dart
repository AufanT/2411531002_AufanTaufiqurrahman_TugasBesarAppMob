import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';
import '../services/auth_service.dart';

/// Pengaturan tampilan, identitas pemilik, dan atribusi TMDB.
class SettingsPage extends StatelessWidget {
  final AuthService auth;

  const SettingsPage({super.key, required this.auth});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<SettingsProvider>().isDark;

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        children: [
          const SizedBox(height: 24),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: Icon(
              isDark ? Icons.dark_mode : Icons.light_mode,
              // Key berbeda menandai child baru, sehingga animasi berjalan.
              key: ValueKey(isDark),
              size: 96,
            ),
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            title: const Text('Mode gelap'),
            value: isDark,
            onChanged: (value) =>
                context.read<SettingsProvider>().setDark(value),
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
            onTap: () async {
              await auth.logout();
              // Halaman ini menumpuk di atas route pertama, yang sekarang
              // sudah berisi LoginPage.
              if (context.mounted) {
                Navigator.popUntil(context, (route) => route.isFirst);
              }
            },
          ),
        ],
      ),
    );
  }
}
