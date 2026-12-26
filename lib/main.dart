import 'package:flutter/material.dart';
import 'screens/catalog_screen.dart';
import 'screens/passport_lookup_screen.dart';

void main() {
  runApp(const DesiRootsApp());
}

class DesiRootsApp extends StatelessWidget {
  const DesiRootsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DesiRoots',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B4332)),
        useMaterial3: true,
      ),
      // Option 1: Keep CatalogScreen as home
      home: const CatalogScreen(),
      // Option 2: Uncomment below (and comment above) to open Batch Verification directly
      // home: const PassportLookupScreen(),
      routes: {
        '/verify': (context) => const PassportLookupScreen(),
      },
    );
  }
}
