import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';

import 'alertas.dart';
import 'perfil.dart';
import 'tome_agua.dart';

class HistorialConsumoScreen extends StatefulWidget {
  const HistorialConsumoScreen({super.key});

  @override
  State<HistorialConsumoScreen> createState() => _HistorialConsumoScreenState();
}

class _HistorialConsumoScreenState extends State<HistorialConsumoScreen> {
  DateTime _inicioSemana = _calcularInicioSemana(DateTime.now());

  static DateTime _calcularInicioSemana(DateTime fecha) {
    return fecha.subtract(Duration(days: fecha.weekday % 7));
  }

  Future<List<Map<String, dynamic>>> obtenerConsumoSemana(
    DateTime inicioSemana,
  ) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return [];

    final firestore = FirebaseFirestore.instance;
    List<Map<String, dynamic>> dias = [];

    for (int i = 0; i < 7; i++) {
      final dia = inicioSemana.add(Duration(days: i));
      final fecha = dia.toIso8601String().substring(0, 10);

      final doc =
          await firestore
              .collection('usuarios')
              .doc(userId)
              .collection('consumo_agua')
              .doc(fecha)
              .get();

      final data = doc.data();
      final cantidad = data?['cantidad'] ?? 0;
      final meta = data?['meta'] ?? 2000;

      dias.add({
        "nombre": _nombreDia(i),
        "fecha": dia,
        "cantidad": cantidad,
        "meta": meta,
        "cumplioMeta": cantidad >= meta,
      });
    }

    return dias;
  }

  String _nombreDia(int index) {
    const dias = ['Dom', 'Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb'];
    return dias[index];
  }

  List<BarChartGroupData> _crearBarras(List<Map<String, dynamic>> dias) {
    int index = 0;
    return dias.map((dia) {
      final cumplio = dia["cumplioMeta"] as bool;
      return BarChartGroupData(
        x: index++,
        barRods: [
          BarChartRodData(
            toY: (dia["cantidad"] as int).toDouble(),
            color: cumplio ? Colors.green : Colors.lightBlue,
            width: 14,
            borderRadius: BorderRadius.circular(6),
          ),
        ],
      );
    }).toList();
  }

  String _formatearTitulo(DateTime inicioSemana) {
    const meses = [
      'Ene',
      'Feb',
      'Mar',
      'Abr',
      'May',
      'Jun',
      'Jul',
      'Ago',
      'Sep',
      'Oct',
      'Nov',
      'Dic',
    ];
    return "Semana del ${inicioSemana.day} ${meses[inicioSemana.month - 1]} ${inicioSemana.year}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEAF2FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7FAFF),
        elevation: 0,
        title: Row(
          children: [
            Image.asset("assets/gota.png", height: 40),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    "Aqualert",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontStyle: FontStyle.italic,
                      fontSize: 20,
                      color: Color(0xFF3C5A99),
                    ),
                  ),
                  Text(
                    "Historial de consumo",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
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
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.indigo),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AlertasScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios, color: Colors.indigo),
                  onPressed: () {
                    setState(() {
                      _inicioSemana = _inicioSemana.subtract(
                        const Duration(days: 7),
                      );
                    });
                  },
                ),
                const SizedBox(width: 12),
                Text(
                  _formatearTitulo(_inicioSemana),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.indigo,
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  icon: const Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.indigo,
                  ),
                  onPressed: () {
                    setState(() {
                      _inicioSemana = _inicioSemana.add(
                        const Duration(days: 7),
                      );
                    });
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: obtenerConsumoSemana(_inicioSemana),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final dias = snapshot.data ?? [];
                final valores = dias.map((d) => d["cantidad"] as int).toList();

                if (valores.isEmpty || valores.every((v) => v == 0)) {
                  return const Center(
                    child: Text("No hay registros esta semana."),
                  );
                }

                final mayor = valores.reduce((a, b) => a > b ? a : b);
                final menor = valores.reduce((a, b) => a < b ? a : b);
                final diaMayor = valores.indexOf(mayor);
                final diaMenor = valores.indexOf(menor);
                final totalSemanal = valores.fold(0, (sum, v) => sum + v);
                final promedio =
                    valores.isNotEmpty ? totalSemanal ~/ valores.length : 0;

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDDE9F9),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "📈 Promedio diario: $promedio ml",
                              style: const TextStyle(fontSize: 16),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              "❇️ Día con mayor consumo: ${dias[diaMayor]["nombre"]} - $mayor ml",
                              style: const TextStyle(fontSize: 16),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              "⚠️ Día con menor consumo: ${dias[diaMenor]["nombre"]} - $menor ml",
                              style: const TextStyle(fontSize: 16),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              "💧 Total semanal: ${(totalSemanal / 1000).toStringAsFixed(1)} L",
                              style: const TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Consumo diario:",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.indigoAccent,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: SizedBox(
                          height: 180,
                          child: BarChart(
                            BarChartData(
                              maxY: 3000,
                              barGroups: _crearBarras(dias),
                              titlesData: FlTitlesData(
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    interval: 500,
                                    getTitlesWidget: (value, meta) {
                                      return Text(
                                        '${value.toInt()} ml',
                                        style: const TextStyle(fontSize: 10),
                                      );
                                    },
                                    reservedSize: 44,
                                  ),
                                ),
                                rightTitles: AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                topTitles: AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (value, meta) {
                                      final i = value.toInt();
                                      if (i >= 0 && i < dias.length) {
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            top: 8.0,
                                          ),
                                          child: Text(
                                            dias[i]["nombre"],
                                            style: const TextStyle(
                                              fontSize: 12,
                                            ),
                                          ),
                                        );
                                      }
                                      return const SizedBox.shrink();
                                    },
                                  ),
                                ),
                              ),
                              gridData: FlGridData(show: true),
                              borderData: FlBorderData(show: false),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Center(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const TomeAgua(),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.blue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                              side: const BorderSide(color: Colors.blue),
                            ),
                          ),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                            child: Text(
                              "Volver",
                              style: TextStyle(fontSize: 16),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
