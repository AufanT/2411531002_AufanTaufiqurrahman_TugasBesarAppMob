import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'pages/home_page.dart';
import 'providers/watchlist_provider.dart';
import 'services/tmdb_service.dart';
import 'services/watchlist_db.dart';

Future<void> main() async {
  // Wajib dipanggil sebelum plugin native (Firebase) dipakai.
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Di atas MaterialApp supaya semua halaman yang di-push bisa membacanya.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          // lazy: false: watchlist langsung dimuat saat aplikasi dibuka.
          lazy: false,
          create: (_) => WatchlistProvider(WatchlistDb())..load(),
        ),
      ],
      child: MaterialApp(
        title: 'Tontonin 2011',
        theme: ThemeData(
          fontFamily: 'Poppins',
          // Mode gelap sebagai default (DESIGN.md).
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.indigo,
            brightness: Brightness.dark,
          ),
        ),
        // Sementara: nanti diganti halaman login.
        home: HomePage(service: TmdbService()),
      ),
    );
  }
}
