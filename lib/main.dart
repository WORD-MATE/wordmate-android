import 'package:flutter/material.dart';

import 'design_system/design_system.dart';

void main() {
  runApp(const WordMateApp());
}

class WordMateApp extends StatelessWidget {
  const WordMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WORD MATE',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const Scaffold(body: Center(child: Text('WORD MATE'))),
    );
  }
}
