import 'package:flutter/material.dart';
import 'package:projeto_flutter/pages/principal_page.dart';

void main() => runApp(const SaboreApp());

class SaboreApp extends StatelessWidget {
  const SaboreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Saborê',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFD9541E)),
        scaffoldBackgroundColor: const Color(0xFFFFF8F3),
        useMaterial3: true,
      ),
      home: const PrincipalPage(),
    );
  }
}
