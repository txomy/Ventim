import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riverpod;
import 'package:firebase_core/firebase_core.dart';
import 'package:ventim_v1/config/router.dart';
import 'package:ventim_v1/features/auth/presentation/controllers/auth_controller.dart';
import 'package:ventim_v1/features/auth/domain/usecases/login_usecase.dart';
import 'package:ventim_v1/features/auth/domain/usecases/logout_usecase.dart';
import 'package:ventim_v1/features/auth/domain/usecases/register_usecase.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    riverpod.ProviderScope( // ✅ für Riverpod
      child: ChangeNotifierProvider(
        create: (_) => AuthController(
          loginUseCase: LoginUseCase(FirebaseAuth.instance),
          logoutUseCase: LogoutUseCase(FirebaseAuth.instance),
          registerUseCase: RegisterUseCase(FirebaseAuth.instance),
        ),
        child: const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Ventim',
      routerConfig: router,
      theme: ThemeData(
        useMaterial3: true,
      ),
    );
  }
}
