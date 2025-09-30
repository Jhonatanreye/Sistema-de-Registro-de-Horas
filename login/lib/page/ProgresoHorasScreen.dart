import 'package:flutter/material.dart';
import '../src/api_login.dart';
import 'package:http/http.dart' as http;
// Comentamos fl_chart temporalmente
// import 'package:fl_chart/fl_chart.dart';

class ProgresoHorasScreen extends StatefulWidget {
  final String token;

  const ProgresoHorasScreen({Key? key, required this.token}) : super(key: key);

  @override
  _ProgresoHorasScreenState createState() => _ProgresoHorasScreenState();
}

class _ProgresoHorasScreenState extends State<ProgresoHorasScreen> {
  final _apiService = ApiService(client: http.Client());
  bool _isLoading = true;
  String _errorMessage = '';
  List<Map<String, dynamic>> _departamentosData = [];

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
      
      print('Datos de departamentos: ${departamentos['data']}');
      print('Datos de alumnos: ${alumnos['data']}');
      
      if (departamentos['success'] && alumnos['success']) {
        final List<dynamic> departamentosList = departamentos['data'];
        final List<dynamic> alumnosList = alumnos['data'];
        
        // Contar alumnos y horas por departamento
        final Map<String, Map<String, dynamic>> datosPorDepartamento = {};
        
        // Inicializar el mapa con los departamentos
        for (var depto in departamentosList) {
          final deptoId = depto['id']?.toString();
          if (deptoId != null) {
            datosPorDepartamento[deptoId] = {
              'nombre': depto['nombre'],
              'alumnos': 0,
              'horas': 0.0,
              'horas_requeridas': 0.0,
            };
            print('Departamento inicializado: ${depto['nombre']} (ID: $deptoId)');
          }
        }

        // Procesar alumnos y sus horas
        for (var alumno in alumnosList) {
          final deptoId = alumno['departamento_id']?.toString();
          print('Procesando alumno: ${alumno['nombre']} - Departamento ID: $deptoId');
          
          if (deptoId != null && datosPorDepartamento.containsKey(deptoId)) {
            // Incrementar contador de alumnos
            datosPorDepartamento[deptoId]!['alumnos']++;
            
            // Sumar horas de los planes de trabajo
            if (alumno['planes_trabajo'] != null) {
              final List<dynamic> planes = alumno['planes_trabajo'];
              double horasAlumno = 0.0;
              double horasRequeridasAlumno = 0.0;
              
              print('Planes de trabajo del alumno: $planes');
              
              // Sumar horas completadas y requeridas de cada plan
              for (var plan in planes) {
                if (plan['pivot'] != null) {
                  final horasPlan = (plan['pivot']['horas_completadas'] as num?)?.toDouble() ?? 0.0;
                  final horasReqPlan = (plan['horas_requeridas'] as num?)?.toDouble() ?? 0.0;
                  horasAlumno += horasPlan;
                  horasRequeridasAlumno += horasReqPlan;
                  print('Plan: ${plan['nombre']}');
                  print('  - Horas completadas: $horasPlan');
                  print('  - Horas requeridas: $horasReqPlan');
                }
              }
              
              // Sumar al total del departamento
              datosPorDepartamento[deptoId]!['horas'] += horasAlumno;
              datosPorDepartamento[deptoId]!['horas_requeridas'] += horasRequeridasAlumno;
              print('Total horas del alumno: $horasAlumno');
              print('Total horas requeridas del alumno: $horasRequeridasAlumno');
              print('Total horas del departamento ${datosPorDepartamento[deptoId]!['nombre']}: ${datosPorDepartamento[deptoId]!['horas']}');
              print('Total horas requeridas del departamento: ${datosPorDepartamento[deptoId]!['horas_requeridas']}');
            }
          }
        }

        print('Datos finales por departamento: $datosPorDepartamento');

        setState(() {
          _departamentosData = datosPorDepartamento.values.map((depto) {
            final datos = {
              'nombre': depto['nombre'],
              'horas': depto['horas'],
              'horas_requeridas': depto['horas_requeridas'],
              'alumnos': depto['alumnos'],
            };
            print('Datos para mostrar: $datos');
            return datos;
          }).toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Error al cargar los datos de departamentos o alumnos';
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error en _cargarDatos: $e');
      setState(() {
        _errorMessage = 'Error al cargar los datos: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  // Reemplazamos el gráfico por una vista de tabla temporal
  Widget _buildDataTable() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(label: Text('Departamento')),
          DataColumn(label: Text('Horas Trabajadas')),
          DataColumn(label: Text('Horas Requeridas')),
          DataColumn(label: Text('Alumnos')),
        ],
        rows: _departamentosData.map((depto) => DataRow(
          cells: [
            DataCell(Text(depto['nombre'] ?? 'Sin nombre')),
            DataCell(Text(depto['horas']?.toString() ?? '0')),
            DataCell(Text(depto['horas_requeridas']?.toString() ?? '0')),
            DataCell(Text(depto['alumnos']?.toString() ?? '0')),
          ],
        )).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        title: const Text('Progreso por Departamento'),
        backgroundColor: Colors.blue,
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
                          backgroundColor: Colors.blue,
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
                        'Horas por Departamento',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Reemplazamos el gráfico por la tabla
                      _buildDataTable(),
                      const SizedBox(height: 30),
                      const Divider(),
                      const SizedBox(height: 20),
                      // Lista de departamentos
                      ...(_departamentosData.map((depto) => 
                        Card(
                          elevation: 3,
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  depto['nombre'] ?? 'Sin nombre',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Alumnos: ${depto['alumnos']}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Text(
                                      'Horas: ${depto['horas']} / ${depto['horas_requeridas']}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.blueGrey,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                LinearProgressIndicator(
                                  value: depto['horas_requeridas'] > 0 ? 
                                    (depto['horas'] / depto['horas_requeridas']).clamp(0.0, 1.0) : 0.0,
                                  backgroundColor: Colors.grey.withOpacity(0.2),
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ).toList()),
                    ],
                  ),
                ),
    );
  }
} 