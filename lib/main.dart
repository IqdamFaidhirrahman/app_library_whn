import 'package:flutter/material.dart';
import 'package:library_whn/screens/menu.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF135EA2),

        // Cursor warna biru
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: Color(0xFF135EA2),
          selectionColor: Color(0x33135EA2), // transparan untuk highlight
          selectionHandleColor: Color(0xFF135EA2),
        ),

        // Loading spinner warna biru
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: Color(0xFF135EA2),
        ),

        // DatePicker dan komponen Material lain
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF135EA2),
          primary: const Color(0xFF135EA2),
        ),
      ),
      home: const Scaffold(
        body: Center(
          child: MenuPage(),
        ),
      ),
    );
  }
}
