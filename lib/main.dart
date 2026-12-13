import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'pages/home_page.dart';
import 'services/tmdb_service.dart';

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
    return MaterialApp(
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
    );
  }
}
