import 'package:flutter/material.dart';
import 'pages/cicilan_barang_elektronik.dart';

void main() => runApp(const CicilanApp());

class CicilanApp extends StatelessWidget {
  const CicilanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cicilan Elektronik',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF02569B),
      ),
      home: const  InstallmentApplicationPage(),
    );
  }
}
