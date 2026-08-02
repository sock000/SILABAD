// lib/main.dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/home_nav.dart';
import 'theme/silabat_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    runApp(const SilabatApp());
  } catch (e, st) {
    // Jika inisialisasi gagal, jalankan app yang menampilkan error.
    runApp(ErrorApp(error: e, stack: st));
  }
}

class ErrorApp extends StatelessWidget {
  final Object error;
  final StackTrace stack;
  const ErrorApp({super.key, required this.error, required this.stack});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SILABAT - Init Error',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(
            title: const Text('Firebase Init Error'),
            backgroundColor: Colors.redAccent),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: SelectableText(
            'Terjadi error saat Firebase.initializeApp():\n\n$error\n\nStack trace:\n$stack',
            style: const TextStyle(color: Colors.black87),
          ),
        ),
      ),
    );
  }
}

class SilabatApp extends StatelessWidget {
  const SilabatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SILABAT',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: SilabatColors.pageBg,
      ),
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return Scaffold(
            body: Center(
                child: CircularProgressIndicator(color: SilabatColors.primary)),
          );
        }

        if (snap.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Auth error')),
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Auth error: ${snap.error}',
                  style: const TextStyle(color: Colors.red)),
            ),
          );
        }

        if (snap.hasData) {
          return const HomeNav();
        }

        return const LoginScreen();
      },
    );
  }
}
