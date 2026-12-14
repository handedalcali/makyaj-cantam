import 'package:flutter/material.dart';
import 'models/product.dart';
import 'screens/home_page.dart';
import 'screens/detail_page.dart';
import 'screens/cart_page.dart';

void main() {
  runApp(const MakyajApp());
}

class MakyajApp extends StatefulWidget {
  const MakyajApp({super.key});

  @override
  State<MakyajApp> createState() => _MakyajAppState();
}

class _MakyajAppState extends State<MakyajApp> {
  // Bütün sayfalarda aynı sepet listesi kullanılıyor.
  final List<Product> cart = [];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Makyaj Çantam',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFB4363B)),
        scaffoldBackgroundColor: const Color(0xFFF7F1E8),
        cardColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F1E8),
          foregroundColor: Color(0xFF355E3B),
        ),
      ),
      home: HomePage(cart: cart),
      routes: {
        '/detail': (context) => DetailPage(cart: cart),
        '/cart': (context) => CartPage(cart: cart),
      },
    );
  }
}
