import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'cambiarContraseña.dart';

class EditarPerfilScreen extends StatefulWidget {
  final String? usuario;
  final String? edad;
  final String? genero;
  final String? correo;

  const EditarPerfilScreen({
    super.key,
    this.usuario,
    this.edad,
    this.genero,
    this.correo,
  });

  @override
  State<EditarPerfilScreen> createState() => _EditarPerfilScreenState();
}

class _EditarPerfilScreenState extends State<EditarPerfilScreen>
    with SingleTickerProviderStateMixin {
  final _usuarioController = TextEditingController();
  final _edadController = TextEditingController();
  final _generoController = TextEditingController();
  final _correoController = TextEditingController();

  bool _isFormValid = false;

  late AnimationController _animController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  void _checkForm() {
    setState(() {
      _isFormValid =
          _usuarioController.text.isNotEmpty ||
          _edadController.text.isNotEmpty ||
          _generoController.text.isNotEmpty ||
          _correoController.text.isNotEmpty;
    });
  }

  @override
  void initState() {
    super.initState();

    _usuarioController.text = widget.usuario ?? '';
    _edadController.text = widget.edad ?? '';
    _generoController.text = widget.genero ?? '';
    _correoController.text = widget.correo ?? '';

    _usuarioController.addListener(_checkForm);
    _edadController.addListener(_checkForm);
    _generoController.addListener(_checkForm);
    _correoController.addListener(_checkForm);

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));

    _fadeAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeIn));

    _animController.forward();
  }

  @override
  void dispose() {
    _usuarioController.dispose();
    _edadController.dispose();
    _generoController.dispose();
    _correoController.dispose();
    _animController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      fillColor: Colors.white,
      filled: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      isDense: true,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.indigo),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.indigo, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.indigo),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
            const SizedBox(width: 4),
            Image.asset('assets/gota.png', width: 40, height: 40),
            const SizedBox(width: 8),
            const Text(
              'Aqualert',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontStyle: FontStyle.italic,
                fontSize: 24,
                color: Colors.indigo,
              ),
            ),
          ],
        ),
      ),
      backgroundColor: const Color.fromARGB(255, 194, 217, 246),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: Column(
              children: [
                Image.asset('assets/Bienvenido.png', width: 160, height: 160),
                const SizedBox(height: 10),
                const Text(
                  '¡Actualiza tu perfil para una mejor experiencia!',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.indigo,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 194, 217, 246),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      TextField(
                        controller: _usuarioController,
                        decoration: _inputDecoration('Usuario'),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _edadController,
                        decoration: _inputDecoration('Edad'),
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        value:
                            _generoController.text.isNotEmpty
                                ? _generoController.text
                                : null,
                        items: const [
                          DropdownMenuItem(
                            value: 'Mujer',
                            child: Text('Mujer'),
                          ),
                          DropdownMenuItem(
                            value: 'Hombre',
                            child: Text('Hombre'),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _generoController.text = value!;
                            _checkForm();
                          });
                        },
                        decoration: _inputDecoration('Género'),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _correoController,
                        decoration: _inputDecoration('Correo'),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          icon: const Icon(
                            Icons.lock_outline,
                            color: Colors.indigo,
                          ),
                          label: const Text(
                            'Cambiar contraseña',
                            style: TextStyle(color: Colors.indigo),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.indigo),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            backgroundColor: Colors.white,
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) =>
                                        const CambiarContrasenaScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed:
                        _isFormValid
                            ? () async {
                              final currentUser =
                                  FirebaseAuth.instance.currentUser;

                              if (currentUser == null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Usuario no autenticado'),
                                  ),
                                );
                                return;
                              }

                              try {
                                await FirebaseFirestore.instance
                                    .collection('usuarios')
                                    .doc(currentUser.uid)
                                    .set({
                                      'usuario': _usuarioController.text.trim(),
                                      'edad': _edadController.text.trim(),
                                      'genero': _generoController.text.trim(),
                                      'correo': _correoController.text.trim(),
                                    }, SetOptions(merge: true));

                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Perfil actualizado correctamente',
                                    ),
                                  ),
                                );

                                Navigator.pop(context, {
                                  'usuario': _usuarioController.text,
                                  'edad': _edadController.text,
                                  'genero': _generoController.text,
                                  'correo': _correoController.text,
                                });
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Error al guardar: $e'),
                                  ),
                                );
                              }
                            }
                            : null,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: Colors.indigo,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey.shade300,
                      disabledForegroundColor: Colors.grey,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Guardar Cambios',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
