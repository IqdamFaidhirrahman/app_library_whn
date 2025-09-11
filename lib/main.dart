import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:library_whn/presentation/screens/menu.dart';

// logic & data
import 'package:library_whn/logic/koleksi/koleksi_bloc.dart';
import 'package:library_whn/data/repositories/koleksi_repository.dart';
import 'package:library_whn/core/api/api_client.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final apiClient = ApiClient();
    final repository = KoleksiRepository(apiClient: apiClient);

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => KoleksiBloc(repository),
        ),
      ],
      child: MaterialApp(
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
        home: const MenuPage(),
      ),
    );
  }
}
