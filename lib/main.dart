import 'package:aqualert/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'package:firebase_auth/firebase_auth.dart';

import 'screens/bienvenida.dart';
import 'screens/tome_agua.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const AqualertApp());
}

class AqualertApp extends StatelessWidget {
  const AqualertApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Aqualert',
      // Cambia home para que escuche el estado de autenticación
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // Mientras Firebase verifica el estado, muestra un cargando
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          // Si el usuario está logueado, muestra la pantalla para tomar agua
          if (snapshot.hasData) {
            return const TomeAgua();
          }

          // Si no hay usuario logueado, muestra la pantalla de bienvenida (login)
          return const BienvenidaScreen();
        },
      ),
    );
  }
}
