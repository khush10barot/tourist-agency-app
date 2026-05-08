import 'package:flutter/material.dart';
import 'list_screen.dart';
import 'detail_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // hiding the debug banner
      title: 'Tourist Agency',

      // The app's colour theme
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),

      initialRoute: '/',

      routes: {
        '/': (context) => const ListScreen(),
        '/detail': (context) => const DetailScreen(),
      },
    );
  }
}
