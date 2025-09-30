import 'package:flutter/material.dart';
import '../src/api_login.dart';
import 'package:http/http.dart' as http;
// Comentamos fl_chart temporalmente
// import 'package:fl_chart/fl_chart.dart';

class ProgresoMensualScreen extends StatefulWidget {
  final String token;

  const ProgresoMensualScreen({Key? key, required this.token}) : super(key: key);

  @override
  _ProgresoMensualScreenState createState() => _ProgresoMensualScreenState();
}

class _ProgresoMensualScreenState extends State<ProgresoMensualScreen> {
  final _apiService = ApiService(client: http.Client());
  bool _isLoading = true;
  String _errorMessage = '';
  List<Map<String, dynamic>> _progresoMensual = [];

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final alumnos = await _apiService.obtenerAlumnos(widget.token);
      if (alumnos['success']) {
        final List<dynamic> alumnosList = alumnos['data'];
        final Map<String, double> horasPorMes = {};

        // Inicializar todos los meses con 0 horas
        final meses = [
          'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
          'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
        ];
        for (var mes in meses) {
          horasPorMes[mes] = 0;
        }

        // Obtener horas por mes para cada alumno
        for (var alumno in alumnosList) {
          final horasMes = await _apiService.obtenerHorasPorMes(alumno['id']?.toString() ?? '', widget.token);
          if (horasMes['success']) {
            final List<dynamic> horasData = horasMes['data'] ?? [];
            for (var registro in horasData) {
              if (registro['mes'] != null && registro['horas'] != null) {
                final mesIndex = registro['mes'] - 1; // Convertir mes numérico a índice (0-11)
                if (mesIndex >= 0 && mesIndex < meses.length) {
                  final mes = meses[mesIndex];
                  horasPorMes[mes] = (horasPorMes[mes] ?? 0) + (double.tryParse(registro['horas'].toString()) ?? 0);
                }
              }
            }
          }
        }

        // Convertir a lista para mostrar
        setState(() {
          _progresoMensual = meses.map((mes) => {
            'mes': mes,
            'horas': horasPorMes[mes] ?? 0,
          }).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error al cargar los datos: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  // Reemplazamos el gráfico por una tabla de datos
  Widget _buildDataTable() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(label: Text('Mes')),
          DataColumn(label: Text('Horas Trabajadas')),
        ],
        rows: _progresoMensual.map((mes) => DataRow(
          cells: [
            DataCell(Text(mes['mes'] ?? '')),
            DataCell(Text(mes['horas']?.toString() ?? '0')),
          ],
        )).toList(),
      ),
    );
  }

  Widget _buildMesCard(Map<String, dynamic> mes) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.pink.withOpacity(0.1),
              Colors.pink.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              mes['mes'],
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey,
              ),
            ),
            Row(
              children: [
                const Icon(Icons.access_time, color: Colors.pink, size: 20),
                const SizedBox(width: 8),
                Text(
                  '${mes['horas']} horas',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.pink,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        title: const Text('Progreso Mensual'),
        backgroundColor: Colors.pink,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage.isNotEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _errorMessage,
                        style: const TextStyle(color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _cargarDatos,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.pink,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Horas Trabajadas por Mes',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.pink,
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Reemplazamos el gráfico por la tabla
                      _buildDataTable(),
                      const SizedBox(height: 30),
                      const Divider(),
                      const SizedBox(height: 20),
                      const Text(
                        'Detalle por Mes',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.pink,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Lista de meses con sus horas
                      ..._progresoMensual.map((mes) => 
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _buildMesCard(mes),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
} 