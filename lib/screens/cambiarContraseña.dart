import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CambiarContrasenaScreen extends StatefulWidget {
  const CambiarContrasenaScreen({super.key});

  @override
  State<CambiarContrasenaScreen> createState() =>
      _CambiarContrasenaScreenState();
}

class _CambiarContrasenaScreenState extends State<CambiarContrasenaScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController actualController = TextEditingController();
  final TextEditingController nuevaController = TextEditingController();
  final TextEditingController confirmarController = TextEditingController();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  bool _cargando = false;
  String _mensaje = '';

  double _opacity = 0.0;
  double _offsetY = 20.0;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 300), () {
      setState(() {
        _opacity = 1.0;
        _offsetY = 0.0;
      });
    });
  }

  Future<void> _cambiarContrasena() async {
    final user = _auth.currentUser;

    final cred = EmailAuthProvider.credential(
      email: user!.email!,
      password: actualController.text.trim(),
    );

    if (nuevaController.text != confirmarController.text) {
      setState(() {
        _mensaje = "Las contraseñas no coinciden.";
      });
      return;
    }

    setState(() {
      _cargando = true;
      _mensaje = '';
    });

    try {
      await user.reauthenticateWithCredential(cred);
      await user.updatePassword(nuevaController.text.trim());

      setState(() {
        _mensaje = 'Contraseña actualizada con éxito.';
      });

      // Opcional: Regresar después de éxito
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      setState(() {
        _mensaje = 'Error: ${e.message}';
      });
    } finally {
      setState(() {
        _cargando = false;
      });
    }
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      filled: true,
      fillColor: Colors.blue[50],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cambiar contraseña'),
        backgroundColor: const Color.fromARGB(255, 63, 154, 181),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset('assets/Bienvenido.png', width: 160, height: 160),
              const SizedBox(height: 8),

              // Texto animado
              AnimatedOpacity(
                opacity: _opacity,
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeOut,
                child: Transform.translate(
                  offset: Offset(0, _offsetY),
                  child: const Text(
                    'Actualiza tu contraseña',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Ingresa tus datos:',
                  style: TextStyle(fontSize: 18, color: Colors.grey[800]),
                ),
              ),

              const SizedBox(height: 10),

              TextField(
                controller: actualController,
                obscureText: true,
                decoration: _inputDecoration('Contraseña actual'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nuevaController,
                obscureText: true,
                decoration: _inputDecoration('Nueva contraseña'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: confirmarController,
                obscureText: true,
                decoration: _inputDecoration('Confirmar nueva contraseña'),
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
                  onPressed: _cargando ? null : _cambiarContrasena,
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
                      _cargando
                          ? const CircularProgressIndicator(
                            color: Colors.indigo,
                          )
                          : const Text(
                            'Guardar nueva contraseña',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.indigo,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _mensaje,
                style: TextStyle(
                  color: _mensaje.contains('éxito') ? Colors.green : Colors.red,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
