import 'package:flutter/material.dart';
import 'app/shell_scaffold.dart';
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
      home: const ShellScaffold(),
      routes: {
        '/verify': (context) => const PassportLookupScreen(),
      },
    );
  }
}