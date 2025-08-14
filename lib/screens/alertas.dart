import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'perfil.dart';
import 'tome_agua.dart';

class AlertasScreen extends StatefulWidget {
  const AlertasScreen({super.key});

  @override
  State<AlertasScreen> createState() => _AlertasScreenState();
}

class _AlertasScreenState extends State<AlertasScreen> {
  List<Map<String, String>> horarios = [];
  int _metaDiaria = 0;
  bool metaEstablecida = false;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    final prefs = await SharedPreferences.getInstance();
    final meta = prefs.getInt('meta_diaria');

    if (meta != null) {
      _metaDiaria = meta;
      metaEstablecida = true;

      final horariosGuardados = prefs.getString('horarios_personalizados');
      if (horariosGuardados != null) {
        final List<dynamic> lista = jsonDecode(horariosGuardados);
        horarios = List<Map<String, String>>.from(lista);
      } else {
        horarios = _generarHorarios(_metaDiaria);
      }
    } else {
      _metaDiaria = 0;
      horarios = [];
    }

    setState(() {});
  }

  List<Map<String, String>> _generarHorarios(int meta) {
    final tomas = meta ~/ 250;
    final List<Map<String, String>> lista = [];
    final inicio = TimeOfDay(hour: 8, minute: 0);
    final intervalo = (10 * 60) ~/ tomas;

    for (int i = 0; i < tomas; i++) {
      final totalMin = inicio.hour * 60 + inicio.minute + i * intervalo;
      final hora = TimeOfDay(hour: totalMin ~/ 60, minute: totalMin % 60);
      lista.add({"hora": hora.format(context), "cantidad": "250 ml"});
    }
    return lista;
  }

  Future<void> _editarHorario(int index) async {
    final horaActual = horarios[index]['hora']!;
    final partes = horaActual.split(RegExp(r'[: ]'));
    int hora = int.parse(partes[0]);
    int minuto = int.parse(partes[1]);
    final esPM = hora < 12 && partes.last == 'PM';
    if (esPM) hora += 12;

    final horaInicial = TimeOfDay(hour: hora, minute: minuto);
    final nuevaHora = await showTimePicker(
      context: context,
      initialTime: horaInicial,
    );

    if (nuevaHora != null) {
      setState(() {
        horarios[index]['hora'] = nuevaHora.format(context);
      });
    }
  }

  Future<void> _guardarHorariosPersonalizados() async {
    final prefs = await SharedPreferences.getInstance();
    final json = jsonEncode(horarios);
    await prefs.setString('horarios_personalizados', json);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Horarios guardados exitosamente 💾"),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 165, 192, 240),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.indigo),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Image.asset("assets/gota.png", height: 30),
            const SizedBox(width: 6),
            const Flexible(
              child: Text(
                "Aqualert",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                  color: Colors.indigo,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline, color: Colors.indigo),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const PerfilScreen()),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFDDE9F9),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_today,
                    size: 36,
                    color: Colors.blue,
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Meta diaria: $_metaDiaria ml",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        metaEstablecida
                            ? "Distribución: 250 ml"
                            : "Distribución: -- ml",
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child:
                  horarios.isEmpty
                      ? const Center(
                        child: Text(
                          "No hay horarios establecidos aún.",
                          style: TextStyle(fontSize: 16, color: Colors.black54),
                        ),
                      )
                      : ListView.builder(
                        itemCount: horarios.length,
                        itemBuilder: (context, index) {
                          final horario = horarios[index];
                          return Container(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Colors.blue.shade800,
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.circular(24),
                              color: Colors.white,
                            ),
                            child: ListTile(
                              leading: const Icon(
                                Icons.water_drop_outlined,
                                color: Colors.blue,
                              ),
                              title: Text(
                                "${horario["hora"]}  --  ${horario["cantidad"]}",
                                style: const TextStyle(fontSize: 16),
                              ),
                              trailing: const Icon(
                                Icons.edit,
                                color: Colors.blue,
                              ),
                              onTap: () => _editarHorario(index),
                            ),
                          );
                        },
                      ),
            ),
            if (!metaEstablecida)
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const TomeAgua()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  elevation: 4,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 14,
                  ),
                ),
                child: const Text("Establecer meta diaria"),
              )
            else
              ElevatedButton(
                onPressed: _guardarHorariosPersonalizados,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.indigo,
                  side: const BorderSide(color: Colors.indigo),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  elevation: 4,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 14,
                  ),
                ),
                child: const Text("Guardar", style: TextStyle(fontSize: 16)),
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
