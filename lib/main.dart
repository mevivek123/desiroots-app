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
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1B4332),
          primary: const Color(0xFF1B4332),
          surface: const Color(0xFFF6F8F5),
        ),
        scaffoldBackgroundColor: const Color(0xFFF6F8F5),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1B4332),
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
        ),
      ),
      home: const ShellScaffold(),
      routes: {
        '/verify': (context) => const PassportLookupScreen(),
      },
    );
  }
}
