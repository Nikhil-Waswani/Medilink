import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:medilink/LandingPage.dart';
import 'package:medilink/LoginPage.dart';
import 'package:medilink/PaymentPage.dart';
import 'package:medilink/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MediLink Client Dashboard',
      theme: ThemeData(
        primaryColor: const Color(0xFF135BEC),
        useMaterial3: true,
      ),
      home: const MediLinkApp(),
    );
  }
}
