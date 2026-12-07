import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'base/routes/router.dart';

final class GHDeckApp extends StatefulWidget {
  const GHDeckApp({super.key});

  @override
  State<GHDeckApp> createState() => _GHDeckAppState();
}

final class _GHDeckAppState extends State<GHDeckApp> {
  late final GoRouter _router = createRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'GH Deck',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal, brightness: Brightness.dark),
      ),
      routerConfig: _router,
    );
  }
}
