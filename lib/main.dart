import 'package:flutter/material.dart';
import 'package:resgate_pet_v2/pages/homepage.dart';

void main() {
  runApp(const ResgatePetApp());
}

class ResgatePetApp extends StatelessWidget {
  const ResgatePetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Resgate Pet',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
      ),
      home: const HomePage(),
    );
  }
}
