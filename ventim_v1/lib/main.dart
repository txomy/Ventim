import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:ventim_v1/config/router.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Ventim',
      routerConfig: router, // <- hier kommt dein GoRouter rein
      theme: ThemeData(
        useMaterial3: true,
      ),
    );
  }
}
