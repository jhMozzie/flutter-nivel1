import 'package:flutter/material.dart';
import 'features/home/home_screen.dart';

void main() {
  runApp(const FlutterNivel1App());
}

class FlutterNivel1App extends StatelessWidget {
  const FlutterNivel1App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter NIVEL 1',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C63FF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF0A0A0A),
      ),
      home: const HomeScreen(),
    );
  }
}
