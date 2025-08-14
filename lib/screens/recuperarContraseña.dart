import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RecuperarContrasenaScreen extends StatefulWidget {
  const RecuperarContrasenaScreen({super.key});

  @override
  State<RecuperarContrasenaScreen> createState() =>
      _RecuperarContrasenaScreenState();
}

class _RecuperarContrasenaScreenState extends State<RecuperarContrasenaScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _emailController = TextEditingController();
  bool _isSending = false;

  // Variables para animación
  double _opacity = 0.0;
  double _offsetY = 20.0;

  @override
  void initState() {
    super.initState();

    // Inicia la animación después de que el widget está listo
    Future.delayed(const Duration(milliseconds: 300), () {
      setState(() {
        _opacity = 1.0;
        _offsetY = 0.0;
      });
    });
  }

  Future<void> _enviarCorreoRecuperacion() async {
    setState(() => _isSending = true);
    try {
      final email = _emailController.text.trim();
      if (email.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Por favor, ingresa tu correo.')),
        );
        setState(() => _isSending = false);
        return;
      }

      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Se ha enviado un enlace para restablecer tu contraseña.',
          ),
        ),
      );

      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? 'Error al enviar el correo')),
      );
    } finally {
      setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recuperar contraseña'),
        backgroundColor: const Color.fromARGB(255, 63, 154, 181),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset('assets/Bienvenido.png', width: 160, height: 160),
            const SizedBox(height: 8),

            // Texto con animación fade + movimiento hacia arriba
            AnimatedOpacity(
              opacity: _opacity,
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOut,
              child: Transform.translate(
                offset: Offset(0, _offsetY),
                child: const Text(
                  '¡Vamos a ayudarte!',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Ingresa tu correo electrónico:',
                style: TextStyle(fontSize: 18),
              ),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                hintText: 'ejemplo@correo.com',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.blue[50],
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 30),

            Container(
              decoration: BoxDecoration(
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 4,
                    offset: Offset(0, 4),
                  ),
                ],
                borderRadius: BorderRadius.circular(30),
              ),
              child: OutlinedButton(
                onPressed: _isSending ? null : _enviarCorreoRecuperacion,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.indigo, width: 2),
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 50,
                    vertical: 14,
                  ),
                ),
                child:
                    _isSending
                        ? const CircularProgressIndicator(color: Colors.indigo)
                        : const Text(
                          'Enviar correo',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.indigo,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
