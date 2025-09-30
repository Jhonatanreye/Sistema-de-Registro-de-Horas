import 'package:flutter/material.dart';
import '../src/api_login.dart';
import 'package:http/http.dart' as http;
// Comentamos fl_chart temporalmente
// import 'package:fl_chart/fl_chart.dart';

class EstadisticasAsignacionesScreen extends StatefulWidget {
  final String token;

  const EstadisticasAsignacionesScreen({Key? key, required this.token}) : super(key: key);

  @override
  _EstadisticasAsignacionesScreenState createState() => _EstadisticasAsignacionesScreenState();
}

class _EstadisticasAsignacionesScreenState extends State<EstadisticasAsignacionesScreen> {
  final _apiService = ApiService(client: http.Client());
  bool _isLoading = true;
  String _errorMessage = '';
  List<Map<String, dynamic>> _asignacionesData = [];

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
      final departamentos = await _apiService.obtenerDepartamentos(widget.token);
      final alumnos = await _apiService.obtenerAlumnos(widget.token);
      final areas = await _apiService.obtenerAreas(widget.token);
      
      if (departamentos['success'] && alumnos['success'] && areas['success']) {
        final List<dynamic> departamentosList = departamentos['data'];
        final List<dynamic> alumnosList = alumnos['data'];
        final List<dynamic> areasList = areas['data'];
        
        // Crear mapa de áreas por departamento
        final Map<String, List<Map<String, dynamic>>> areasPorDepartamento = {};
        for (var area in areasList) {
          final deptoId = area['departamento_id']?.toString();
          if (deptoId != null) {
            if (!areasPorDepartamento.containsKey(deptoId)) {
              areasPorDepartamento[deptoId] = [];
            }
            areasPorDepartamento[deptoId]!.add({
              'id': area['id'],
              'nombre': area['nombre'],
              'alumnos': 0,
            });
          }
        }
        
        // Contar alumnos por área
        for (var alumno in alumnosList) {
          final areaId = alumno['area_id']?.toString();
          final deptoId = alumno['departamento_id']?.toString();
          
          if (areaId != null && deptoId != null && areasPorDepartamento.containsKey(deptoId)) {
            final area = areasPorDepartamento[deptoId]!.firstWhere(
              (a) => a['id'].toString() == areaId,
              orElse: () => {'id': areaId, 'nombre': 'Área no especificada', 'alumnos': 0},
            );
            area['alumnos']++;
          }
        }
        
        // Preparar datos finales
        setState(() {
          _asignacionesData = departamentosList.map((depto) {
            final deptoId = depto['id']?.toString();
            final areasDepto = areasPorDepartamento[deptoId] ?? [];
            final totalAlumnos = areasDepto.fold<int>(0, (sum, area) => sum + (area['alumnos'] as int));
            
            return {
              'nombre': depto['nombre'],
              'total_alumnos': totalAlumnos,
              'areas': areasDepto,
            };
          }).toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Error al cargar los datos de departamentos, áreas o alumnos';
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

  // Reemplazamos el gráfico por una vista de tabla
  Widget _buildDataTable() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(label: Text('Departamento')),
          DataColumn(label: Text('Alumnos')),
        ],
        rows: _asignacionesData.map((depto) => DataRow(
          cells: [
            DataCell(Text(depto['nombre'] ?? 'Sin nombre')),
            DataCell(Text(depto['total_alumnos']?.toString() ?? '0')),
          ],
        )).toList(),
      ),
    );
  }

  Widget _buildDepartamentoCard(Map<String, dynamic> depto) {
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
              Colors.purple.withOpacity(0.1),
              Colors.purple.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              depto['nombre'],
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey,
              ),
            ),
            const SizedBox(height: 8),
            _buildStatItem(
              Icons.people,
              '${depto['total_alumnos']} alumnos asignados',
              Colors.purple,
            ),
            const SizedBox(height: 12),
            const Text(
              'Áreas:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey,
              ),
            ),
            const SizedBox(height: 8),
            ...(depto['areas'] as List).map((area) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.category, size: 16, color: Colors.purple),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          area['nombre'],
                          style: const TextStyle(
                            color: Colors.blueGrey,
                          ),
                        ),
                      ),
                      Text(
                        '${area['alumnos'] ?? 0}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.purple,
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String text, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(
            color: Colors.blueGrey,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        title: const Text('Estadísticas de Asignaciones'),
        backgroundColor: Colors.purple,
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
                          backgroundColor: Colors.purple,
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
                        'Distribución de Alumnos',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.purple,
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Reemplazamos el gráfico por la tabla
                      _buildDataTable(),
                      const SizedBox(height: 30),
                      const Divider(),
                      const SizedBox(height: 20),
                      const Text(
                        'Detalles por Departamento',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.purple,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ..._asignacionesData.map((depto) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _buildDepartamentoCard(depto),
                          )),
                    ],
                  ),
                ),
    );
  }
} 