import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const CatatanIwanApp());
}

class CatatanIwanApp extends StatelessWidget {
  const CatatanIwanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Catatan Iwan',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green, // Ubah ke hijau untuk tema catatan
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.grey[50],
        appBarTheme: const AppBarTheme(
          elevation: 0,
          backgroundColor: Colors.transparent,
        ),
      ),
      home: const SplashLoginScreen(),
    );
  }
}