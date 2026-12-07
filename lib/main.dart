import 'package:flutter/material.dart';

void main() {
  runApp(const GhDeckApp());
}

/// Root widget. Theme (GHD-00x), routing and the Home dashboard come in later Phase 0 tasks.
class GhDeckApp extends StatelessWidget {
  const GhDeckApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GH Deck',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal, brightness: Brightness.dark),
      ),
      home: const _PlaceholderScreen(),
    );
  }
}

class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.black,
      body: Center(child: Text('GH Deck')),
    );
  }
}
