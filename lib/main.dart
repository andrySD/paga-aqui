import 'package:flutter/material.dart';
import 'package:paga_aqui/features/map/presentation/map_page.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Paga Aquí',
      debugShowCheckedModeBanner: false,
      home: MapPage(),
    );
  }
}
