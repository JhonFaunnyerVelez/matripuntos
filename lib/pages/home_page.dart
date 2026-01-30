import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'login_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Matripuntos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              try {
                // Cierra sesión en Firebase
                await FirebaseAuth.instance.signOut();
                // Intenta desconectar sesión de Google si aplica
                try {
                  await GoogleSignIn().signOut();
                  if (!kIsWeb) await GoogleSignIn().disconnect();
                } catch (_) {
                  // ignora si falla (no crítico)
                }

                // Redirige al login limpiando la pila de rutas
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                  (route) => false,
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error al cerrar sesión: $e')),
                );
              }
            },
            tooltip: 'Cerrar sesión',
          )
        ],
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (user?.photoURL != null)
              CircleAvatar(
                backgroundImage: NetworkImage(user!.photoURL!),
                radius: 40,
              ),
            const SizedBox(height: 12),
            Text(user?.displayName ?? 'Usuario'),
            const SizedBox(height: 6),
            Text(user?.email ?? ''),
          ],
        ),
      ),
    );
  }
}
