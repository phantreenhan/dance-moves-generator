import 'package:flutter/material.dart';

import 'dance_page.dart';

const _background = Color(0xFF161315);

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Điệu nhảy ngẫu nhiên',
      theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: _background),
      home: const DancePage(),
    );
  }
}
