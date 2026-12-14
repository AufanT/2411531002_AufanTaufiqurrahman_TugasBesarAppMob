import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/tmdb_service.dart';
import 'cari_page.dart';
import 'home_page.dart';
import 'koleksi_page.dart';
import 'settings_page.dart';

/// Kerangka setelah login: 4 menu di bawah. Detail di-push di atas halaman ini,
/// jadi tampil tanpa menu bawah.
class MainShell extends StatefulWidget {
  final TmdbService service;
  final AuthService auth;
  final User user; // yang sedang login, ditampilkan di Profil

  const MainShell({
    super.key,
    required this.service,
    required this.auth,
    required this.user,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack menyimpan semua halaman, jadi posisi scroll dan tab tidak
      // hilang saat pindah menu.
      body: IndexedStack(
        index: _index,
        children: [
          // Halaman tersembunyi tetap terpasang. HeroMode hanya aktif untuk tab
          // yang terlihat, supaya poster di tab tersembunyi tidak ikut terbang
          // saat detail dibuka.
          HeroMode(
            enabled: _index == 0,
            child: HomePage(service: widget.service),
          ),
          HeroMode(
            enabled: _index == 1,
            child: CariPage(service: widget.service),
          ),
          const KoleksiPage(),
          SettingsPage(auth: widget.auth, user: widget.user),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(icon: Icon(Icons.search), label: 'Cari'),
          NavigationDestination(
            icon: Icon(Icons.bookmarks_outlined),
            selectedIcon: Icon(Icons.bookmarks),
            label: 'Koleksi',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
