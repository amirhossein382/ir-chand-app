import 'package:flutter/material.dart';
import 'package:flutter_application/screens/home/home.dart';
import 'package:google_fonts/google_fonts.dart';

const Color secondryTextColor = Colors.black45;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IrChand',
      theme: ThemeData(
        colorScheme: const .light(),
        textTheme: GoogleFonts.outfitTextTheme(),
      ),
      home: const HomeScreen(),
    );
  }
}
