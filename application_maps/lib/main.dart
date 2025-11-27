import 'package:flutter/material.dart';
import 'views/map_view.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Projeto Final IFPI',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green), // Verde do IFPI
        useMaterial3: true,
      ),
      home: const MapView(),
    );
  }
}