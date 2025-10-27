import 'package:flutter/material.dart';
import 'package:toko/pages/home_page.dart';
import 'package:toko/pages/tambah_file_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Barang List",
      home: HomePage(),
    );
  }
}