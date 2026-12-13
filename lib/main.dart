import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';
import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'providers/settings_provider.dart';
import 'providers/watchlist_provider.dart';
import 'services/auth_service.dart';
import 'services/tmdb_service.dart';
import 'services/watchlist_db.dart';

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

  // Stream dibuat sekali. Kalau dibuat di build, ganti tema membuat stream
  // baru dan beranda dimuat ulang.
  final Stream<User?> userStream;

  MyApp({super.key, required this.prefs, required this.auth})
    : userStream = auth.authStateChanges();

  ThemeData _tema(Brightness brightness) => ThemeData(
    fontFamily: 'Poppins',
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.indigo,
      brightness: brightness,
    ),
  );

  @override
  Widget build(BuildContext context) {
    // Di atas MaterialApp supaya semua halaman yang di-push bisa membacanya.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),
        ChangeNotifierProvider(
          // lazy: false: watchlist langsung dimuat saat aplikasi dibuka.
          lazy: false,
          create: (_) => WatchlistProvider(WatchlistDb())..load(),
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
              if (snapshot.data == null) return LoginPage(auth: auth);
              return HomePage(service: TmdbService(), auth: auth);
            },
          ),
        ),
      ),
    );
  }
}
