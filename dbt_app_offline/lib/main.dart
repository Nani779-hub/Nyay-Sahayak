import 'package:flutter/material.dart';
import 'splash_screen.dart';

void main() {
  runApp(const DBTApp());
}

class DBTApp extends StatelessWidget {
  const DBTApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DBT System',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const SplashScreen(), // Start with splash animation
    );
  }
}

