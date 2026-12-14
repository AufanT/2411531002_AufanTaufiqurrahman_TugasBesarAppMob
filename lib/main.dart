import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';
import 'pages/login_page.dart';
import 'pages/main_shell.dart';
import 'providers/settings_provider.dart';
import 'providers/watchlist_provider.dart';
import 'services/auth_service.dart';
import 'services/tmdb_service.dart';
import 'services/watchlist_db.dart';
import 'theme.dart';

Future<void> main() async {
  // Wajib dipanggil sebelum plugin native (Firebase) dipakai.
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Dimuat sebelum runApp supaya tema tersimpan langsung dipakai.
  final prefs = await SharedPreferences.getInstance();
  runApp(MyApp(prefs: prefs, auth: AuthService()));
}

class MyApp extends StatelessWidget {
  final SharedPreferences prefs;

  final AuthService auth;

  // service dan db hanya diisi oleh test, untuk diganti yang palsu.
  final TmdbService service;
  final WatchlistDb db;

  // Stream dibuat sekali. Kalau dibuat di build, ganti tema membuat stream
  // baru dan beranda dimuat ulang.
  final Stream<User?> userStream;

  MyApp({
    super.key,
    required this.prefs,
    required this.auth,
    TmdbService? service,
    WatchlistDb? db,
  }) : service = service ?? TmdbService(),
       db = db ?? WatchlistDb(),
       userStream = auth.authStateChanges();

  ThemeData _tema(Brightness brightness) {
    final gelap = brightness == Brightness.dark;
    var warna = ColorScheme.fromSeed(
      seedColor: warnaAksen,
      brightness: brightness,
    );
    // Mode gelap menimpa warna hasil seed dengan warna dari theme.dart.
    if (gelap) {
      warna = warna.copyWith(
        primary: warnaAksen,
        // surface dipakai sebagai latar Scaffold dan AppBar.
        surface: warnaLatar,
        // surfaceContainer* dipakai dialog, bottom sheet, dan kotak poster.
        surfaceContainerLowest: warnaSurface,
        surfaceContainerLow: warnaSurface,
        surfaceContainer: warnaSurface,
        surfaceContainerHigh: warnaSurface,
        surfaceContainerHighest: warnaSurface,
        onSurface: warnaTeks,
        onSurfaceVariant: warnaTeksRedup,
        outlineVariant: warnaGaris,
        // Dipakai tab aktif di Koleksi.
        secondaryContainer: warnaIndikator,
        onSecondaryContainer: warnaTeks,
        // Bukan `error`: warna ini terlalu gelap untuk teks pesan error.
        errorContainer: warnaHapus,
        onErrorContainer: Colors.white,
      );
    }

    // Radius tombol 12, sama dengan poster, bukan pill bawaan Material 3.
    const bentukTombol = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
    );

    return ThemeData(
      fontFamily: 'Poppins',
      colorScheme: warna,
      // Tanpa warna teks, supaya mengikuti mode gelap atau terang.
      textTheme: const TextTheme(
        // Judul halaman. Judul film di detail memperkecilnya jadi 20.
        titleLarge: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
        headlineSmall: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
        // Judul bagian.
        titleMedium: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        // Isi dan keterangan.
        bodyMedium: TextStyle(fontSize: 14),
        bodySmall: TextStyle(fontSize: 12),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(shape: bentukTombol),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(shape: bentukTombol),
      ),
      navigationBarTheme: gelap
          ? const NavigationBarThemeData(
              backgroundColor: warnaNavbar,
              indicatorColor: warnaIndikator,
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Di atas MaterialApp supaya semua halaman yang di-push bisa membacanya.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),
        ChangeNotifierProvider(
          // lazy: false: watchlist langsung dimuat saat aplikasi dibuka.
          lazy: false,
          create: (_) => WatchlistProvider(db)..load(),
        ),
      ],
      // Builder memberi context di bawah MultiProvider.
      child: Builder(
        builder: (context) => MaterialApp(
          title: 'Tontonin 2011',
          theme: _tema(Brightness.light),
          darkTheme: _tema(Brightness.dark),
          themeMode: context.watch<SettingsProvider>().isDark
              ? ThemeMode.dark
              : ThemeMode.light,
          // Halaman utama hanya tampil setelah login.
          home: StreamBuilder<User?>(
            stream: userStream,
            builder: (context, snapshot) {
              // Firebase masih memeriksa sesi login yang tersimpan.
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              final user = snapshot.data;
              if (user == null) return LoginPage(auth: auth);
              return MainShell(service: service, auth: auth, user: user);
            },
          ),
        ),
      ),
    );
  }
}
