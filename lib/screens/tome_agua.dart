import 'dart:async';
import 'dart:math' as math;
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:aqualert/screens/alertas.dart';
import 'perfil.dart';
import 'registro.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TomeAgua extends StatefulWidget {
  const TomeAgua({super.key});

  @override
  State<TomeAgua> createState() => _TomeAguaState();
}

class _TomeAguaState extends State<TomeAgua> {
  String? _metaDiariaSeleccionada;
  int _metaDiaria = 1000;
  int _aguaTomada = 0;
  String? _idUnico; // ID único que se genera solo una vez
  Timer? _timer; // Timer para actualización automática

  final List<String> metas = ['1 litro', '2 litros', '3 litros'];

  double get _porcentaje => _aguaTomada / _metaDiaria;

  @override
  void initState() {
    super.initState();
    _cargarMetaDiaria();
    _cargarConsumoDiario();
    cargarMetaDesdeFirestore(); // Cargar meta desde Firebase
    cargarAguaTomadaDesdeFirestore(); // Cargar agua tomada desde Firebase
    _cargarOGenerarIdUnico(); // Cargar o generar ID único

    // Iniciar timer para actualización automática cada 10 segundos
    _iniciarActualizacionAutomatica();
  }

  @override
  void dispose() {
    _timer?.cancel(); // Cancelar el timer al destruir el widget
    super.dispose();
  }

  void _iniciarActualizacionAutomatica() {
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      // Actualizar datos desde Firebase cada 3 segundos
      cargarMetaDesdeFirestore();
      cargarAguaTomadaDesdeFirestore();
    });
  }

  Future<void> _cargarMetaDiaria() async {
    final prefs = await SharedPreferences.getInstance();
    final metaGuardada = prefs.getInt('meta_diaria');

    if (metaGuardada != null) {
      setState(() {
        _metaDiaria = metaGuardada;

        final seleccion = metas.firstWhere((m) {
          if (m == '1 litro' && _metaDiaria == 1000) return true;
          if (m == '2 litros' && _metaDiaria == 2000) return true;
          if (m == '3 litros' && _metaDiaria == 3000) return true;
          return false;
        }, orElse: () => '');

        _metaDiariaSeleccionada = seleccion.isEmpty ? null : seleccion;
      });
    }
  }

  Future<void> _cargarConsumoDiario() async {
    final prefs = await SharedPreferences.getInstance();
    final fechaHoy = DateTime.now().toIso8601String().substring(0, 10);
    final cantidadGuardada = prefs.getInt("agua_$fechaHoy") ?? 0;

    setState(() {
      _aguaTomada = cantidadGuardada;
    });
  }

  String getDistribucionTexto() {
    if (_metaDiariaSeleccionada == null) return "";
    if (_metaDiaria == 1000) return "4 tomas de 250 ml";
    if (_metaDiaria == 2000) return "8 tomas de 250 ml";
    if (_metaDiaria == 3000) return "12 tomas de 250 ml";
    return "";
  }

  Future<void> guardarConsumoDiario(int cantidad) async {
    final prefs = await SharedPreferences.getInstance();
    final fechaHoy = DateTime.now().toIso8601String().substring(0, 10);
    await prefs.setInt("agua_$fechaHoy", cantidad);
  }

  Future<void> registrarTomaDeAguaEnFirestore(int cantidad) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final ahora = DateTime.now();
    final fechaStr =
        "${ahora.year}-${ahora.month.toString().padLeft(2, '0')}-${ahora.day.toString().padLeft(2, '0')}";

    final docRef = FirebaseFirestore.instance
        .collection('usuarios')
        .doc(user.uid)
        .collection('consumo')
        .doc(fechaStr);

    final doc = await docRef.get();

    if (doc.exists) {
      int anterior = doc['cantidad'] ?? 0;
      await docRef.set({'cantidad': anterior + cantidad});
    } else {
      await docRef.set({'cantidad': cantidad});
    }
  }

  Future<void> guardarMetaEnFirestore(int metaDiaria) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final ahora = DateTime.now();
    final fechaStr =
        "${ahora.year}-${ahora.month.toString().padLeft(2, '0')}-${ahora.day.toString().padLeft(2, '0')}";

    await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(user.uid)
        .collection('metas')
        .doc(fechaStr)
        .set({
          'meta_diaria': metaDiaria,
          'fecha': fechaStr,
          'timestamp': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
  }

  Future<void> guardarAguaTomadaEnFirestore(int aguaTomada) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final ahora = DateTime.now();
    final fechaStr =
        "${ahora.year}-${ahora.month.toString().padLeft(2, '0')}-${ahora.day.toString().padLeft(2, '0')}";

    await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(user.uid)
        .collection('metas')
        .doc(fechaStr)
        .set({
          'agua_tomada': aguaTomada,
          'fecha': fechaStr,
          'timestamp': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
  }

  Future<void> cargarMetaDesdeFirestore() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final ahora = DateTime.now();
    final fechaStr =
        "${ahora.year}-${ahora.month.toString().padLeft(2, '0')}-${ahora.day.toString().padLeft(2, '0')}";

    try {
      final doc =
          await FirebaseFirestore.instance
              .collection('usuarios')
              .doc(user.uid)
              .collection('metas')
              .doc(fechaStr)
              .get();

      if (doc.exists) {
        final metaFirestore = doc['meta_diaria'] as int;
        setState(() {
          _metaDiaria = metaFirestore;

          final seleccion = metas.firstWhere((m) {
            if (m == '1 litro' && _metaDiaria == 1000) return true;
            if (m == '2 litros' && _metaDiaria == 2000) return true;
            if (m == '3 litros' && _metaDiaria == 3000) return true;
            return false;
          }, orElse: () => '');

          _metaDiariaSeleccionada = seleccion.isEmpty ? null : seleccion;
        });

        // También guardar en SharedPreferences para sincronizar
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('meta_diaria', metaFirestore);
      }
    } catch (e) {
      print('Error al cargar meta desde Firestore: $e');
    }
  }

  Future<void> cargarAguaTomadaDesdeFirestore() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final ahora = DateTime.now();
    final fechaStr =
        "${ahora.year}-${ahora.month.toString().padLeft(2, '0')}-${ahora.day.toString().padLeft(2, '0')}";

    try {
      final doc =
          await FirebaseFirestore.instance
              .collection('usuarios')
              .doc(user.uid)
              .collection('metas')
              .doc(fechaStr)
              .get();

      if (doc.exists && doc.data()!.containsKey('agua_tomada')) {
        final aguaTomadaFirestore = doc['agua_tomada'] as int;
        setState(() {
          _aguaTomada = aguaTomadaFirestore;
        });

        // También guardar en SharedPreferences para sincronizar
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt("agua_${fechaStr}", aguaTomadaFirestore);
      }
    } catch (e) {
      print('Error al cargar agua tomada desde Firestore: $e');
    }
  }

  // Función para generar un ID único
  String _generarIdUnico() {
    const String chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final Random random = Random();
    String codigo = '';

    for (int i = 0; i < 6; i++) {
      codigo += chars[random.nextInt(chars.length)];
    }

    return codigo;
  }

  // Función para cargar o generar el ID único
  Future<void> _cargarOGenerarIdUnico() async {
    final prefs = await SharedPreferences.getInstance();
    String? idGuardado = prefs.getString('id_unico_usuario');

    if (idGuardado == null) {
      // Si no existe, generar uno nuevo
      idGuardado = _generarIdUnico();
      await prefs.setString('id_unico_usuario', idGuardado);
      await _guardarIdUnicoEnFirestore(idGuardado);
    }

    setState(() {
      _idUnico = idGuardado;
    });
  }

  // Función para guardar el ID único en Firestore
  Future<void> _guardarIdUnicoEnFirestore(String idUnico) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      await FirebaseFirestore.instance.collection('usuarios').doc(user.uid).set(
        {
          'id_unico': idUnico,
          'fecha_creacion': FieldValue.serverTimestamp(),
          'uid_firebase': user.uid,
        },
        SetOptions(merge: true),
      ); // merge: true para no sobrescribir otros datos
    } catch (e) {
      print('Error al guardar ID único en Firestore: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEAF3FB),
      body: SafeArea(
        child: Column(
          children: [
            const AqualertAppBar(),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 10,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _dropdown(
                    label: "Meta diaria:",
                    value: _metaDiariaSeleccionada,
                    opciones: metas,
                    onChanged: (value) async {
                      setState(() {
                        _metaDiariaSeleccionada = value;
                        if (value == '1 litro') _metaDiaria = 1000;
                        if (value == '2 litros') _metaDiaria = 2000;
                        if (value == '3 litros') _metaDiaria = 3000;
                        _aguaTomada = 0;
                      });

                      final prefs = await SharedPreferences.getInstance();
                      await prefs.setInt('meta_diaria', _metaDiaria);
                      await guardarConsumoDiario(0);
                      await guardarMetaEnFirestore(
                        _metaDiaria,
                      ); // Guardar meta en Firebase
                    },
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Distribución:",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(getDistribucionTexto()),
                    ],
                  ),
                ],
              ),
            ),
            // Mostrar ID único
            if (_idUnico != null)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.indigo.shade100),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Tu ID único:",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _idUnico!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black87,
                          fontFamily: 'monospace',
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Este ID se registra automáticamente en la base de datos",
                        style: TextStyle(fontSize: 10, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    SizedBox(
                      height: 400,
                      width: 150,
                      child: CustomPaint(
                        painter: WaterBottlePainter(_porcentaje.clamp(0, 1)),
                        size: const Size(150, 400),
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              height: 100,
                              width: 100,
                              child: CircularProgressIndicator(
                                value:
                                    _metaDiariaSeleccionada == null
                                        ? 0
                                        : _porcentaje.clamp(0, 1),
                                strokeWidth: 10,
                                backgroundColor: Colors.white,
                                color: Colors.blueAccent,
                              ),
                            ),
                            Text(
                              _metaDiariaSeleccionada == null
                                  ? "0%"
                                  : "${(_porcentaje * 100).clamp(0, 100).toStringAsFixed(0)}%",
                              style: const TextStyle(fontSize: 20),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _metaDiariaSeleccionada == null
                              ? "0 ml / 0 ml"
                              : "$_aguaTomada ml / $_metaDiaria ml",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.indigo,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text("Cada sorbo cuenta 💧"),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () async {
                            if (_metaDiariaSeleccionada == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    "Por favor, selecciona tu meta diaria 💧",
                                  ),
                                  backgroundColor: Colors.blueGrey,
                                  behavior: SnackBarBehavior.floating,
                                  duration: Duration(seconds: 2),
                                ),
                              );
                              return;
                            }

                            if (_aguaTomada >= _metaDiaria) return;

                            setState(() {
                              _aguaTomada += 250;
                              if (_aguaTomada >= _metaDiaria) {
                                _aguaTomada = _metaDiaria;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "¡Felicidades! 🎉Completaste tu meta diaria 🎉",
                                    ),
                                    backgroundColor: Colors.green,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            });

                            await guardarConsumoDiario(_aguaTomada); // Local
                            await registrarTomaDeAguaEnFirestore(
                              250, // Solo registramos 250 ml por sorbo
                            ); // Firebase
                            await guardarAguaTomadaEnFirestore(
                              _aguaTomada,
                            ); // Guardar total en metas
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.indigo,
                            side: const BorderSide(color: Colors.indigo),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            elevation: 4,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 10,
                            ),
                          ),
                          child: const Text("Tomé agua"),
                        ),
                        const SizedBox(height: 10),
                        if (_aguaTomada > 0)
                          TextButton(
                            onPressed: () async {
                              setState(() {
                                _aguaTomada = 0;
                              });
                              await guardarConsumoDiario(0);
                              await guardarAguaTomadaEnFirestore(
                                0,
                              ); // Reiniciar también en Firebase
                            },
                            child: const Text(
                              "Reiniciar",
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const HistorialConsumoScreen(),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.bar_chart,
                  size: 30,
                  color: Colors.indigo,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dropdown({
    required String label,
    required String? value,
    required List<String> opciones,
    required void Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.indigo.shade100),
        borderRadius: BorderRadius.circular(15),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: Text(label),
          items:
              opciones
                  .map(
                    (opcion) => DropdownMenuItem<String>(
                      value: opcion,
                      child: Text(opcion),
                    ),
                  )
                  .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class AqualertAppBar extends StatelessWidget {
  const AqualertAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Image.asset('assets/gota.png', height: 40),
              const SizedBox(width: 8),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Aqualert",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                      fontStyle: FontStyle.italic,
                      color: Colors.indigo,
                    ),
                  ),
                  Text(
                    "Registrar sorbo",
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ],
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.person_outline, color: Colors.indigo),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PerfilScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(width: 16),
              IconButton(
                icon: const Icon(
                  Icons.notifications_none,
                  color: Colors.indigo,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AlertasScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class WaterBottlePainter extends CustomPainter {
  final double waterLevel;
  WaterBottlePainter(this.waterLevel);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final path = Path();
    final centerX = size.width / 2;

    final bottleWidth = size.width * 0.6;
    final neckWidth = bottleWidth * 0.35;
    final neckHeight = size.height * 0.05;
    final shoulderHeight = size.height * 0.1;
    final bodyHeight = size.height * 0.75;
    final baseRadius = 15.0;

    final neckTopY = 0.0;
    final neckBottomY = neckTopY + neckHeight;
    final shoulderBottomY = neckBottomY + shoulderHeight;
    final bodyBottomY = shoulderBottomY + bodyHeight;

    path.moveTo(centerX - neckWidth / 2, neckTopY);
    path.lineTo(centerX - neckWidth / 2, neckBottomY);
    path.quadraticBezierTo(
      centerX - neckWidth / 2,
      neckBottomY,
      centerX - bottleWidth / 2,
      shoulderBottomY,
    );
    path.lineTo(centerX - bottleWidth / 2, bodyBottomY - baseRadius);
    path.quadraticBezierTo(
      centerX - bottleWidth / 2,
      bodyBottomY,
      centerX - bottleWidth / 2 + baseRadius,
      bodyBottomY,
    );
    path.lineTo(centerX + bottleWidth / 2 - baseRadius, bodyBottomY);
    path.quadraticBezierTo(
      centerX + bottleWidth / 2,
      bodyBottomY,
      centerX + bottleWidth / 2,
      bodyBottomY - baseRadius,
    );
    path.lineTo(centerX + bottleWidth / 2, shoulderBottomY);
    path.quadraticBezierTo(
      centerX + neckWidth / 2,
      neckBottomY,
      centerX + neckWidth / 2,
      neckBottomY,
    );
    path.lineTo(centerX + neckWidth / 2, neckTopY);
    path.close();

    paint.color = Colors.blue;
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 4;
    canvas.drawPath(path, paint);

    if (waterLevel > 0) {
      final waterPaint =
          Paint()
            ..color = Colors.lightBlue.withOpacity(0.6)
            ..style = PaintingStyle.fill;

      canvas.save();
      canvas.clipPath(path);

      final totalFillableHeight = neckHeight + shoulderHeight + bodyHeight;
      final waterTop = bodyBottomY - (totalFillableHeight * waterLevel);

      final waterPath = Path();
      waterPath.moveTo(centerX - bottleWidth / 2 + 3, bodyBottomY - 3);

      if (waterLevel < 1.0) {
        for (
          double x = centerX - bottleWidth / 2 + 3;
          x <= centerX + bottleWidth / 2 - 3;
          x += 8
        ) {
          final waveY = 4 * math.sin((x - centerX) * 0.12);
          waterPath.lineTo(x, waterTop + waveY);
        }
      } else {
        waterPath.lineTo(centerX - bottleWidth / 2 + 3, waterTop);
        waterPath.lineTo(centerX + bottleWidth / 2 - 3, waterTop);
      }

      waterPath.lineTo(centerX + bottleWidth / 2 - 3, bodyBottomY - 3);
      waterPath.lineTo(centerX - bottleWidth / 2 + 3, bodyBottomY - 3);
      waterPath.close();

      canvas.drawPath(waterPath, waterPaint);
      canvas.restore();
    }

    paint.color = Colors.blue;
    paint.style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(centerX - neckWidth / 2 - 5, -5, neckWidth + 10, 10),
        const Radius.circular(4),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant WaterBottlePainter oldDelegate) {
    return oldDelegate.waterLevel != waterLevel;
  }
}
