import 'package:flutter/material.dart';
import 'package:fonend_nhug/api/jwt/token_storage.dart';
import 'package:fonend_nhug/screen/HomePage.dart';
import 'package:fonend_nhug/screen/SplashScreen.dart';
import 'package:fonend_nhug/screen/login_register/LoginScreen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Home Security',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
        useMaterial3: true,
      ),
      home: const SplashScreen(), // 🔥 ĐỔI CHỖ NÀY
    );
  }
}