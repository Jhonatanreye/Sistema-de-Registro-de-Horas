import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'DrawerMenu.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

class HorasRegistradasScreen extends StatefulWidget {
  final String alumnoId;
  final String token;
  final String? userName;
  final String? userEmail;
  final Map<String, dynamic>? alumno;

  const HorasRegistradasScreen({
    Key? key,
    required this.alumnoId,
    required this.token,
    this.userName,
    this.userEmail,
    this.alumno,
  }) : super(key: key);

  @override
  _HorasRegistradasScreenState createState() => _HorasRegistradasScreenState();
}

class _HorasRegistradasScreenState extends State<HorasRegistradasScreen> {
  List<dynamic> horasRegistradas = [];
  Map<String, List<dynamic>> horasPorMes = {};
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('es_ES').then((_) {
      _cargarHorasRegistradas();
    });
  }

  void _agruparPorMes(List<dynamic> horas) {
    print('Iniciando agrupación por mes');
    print('Total de horas a agrupar: ${horas.length}');
    horasPorMes.clear();
    for (var hora in horas) {
      print('Procesando hora: $hora');
      try {
        final fecha = DateTime.parse(hora['fecha']);
        final mes = DateFormat('MMMM yyyy', 'es_ES').format(fecha);
        print('Fecha procesada: $fecha, Mes: $mes');
        
        if (!horasPorMes.containsKey(mes)) {
          horasPorMes[mes] = [];
        }
        horasPorMes[mes]!.add(hora);
      } catch (e) {
        print('Error al procesar fecha: $e');
      }
    }
    print('Horas agrupadas final: $horasPorMes');
  }

  Future<void> _cargarHorasRegistradas() async {
    try {
      if (widget.alumnoId.isEmpty) {
        setState(() {
          errorMessage = 'ID de alumno no válido';
          isLoading = false;
        });
        return;
      }

      print('Iniciando carga de horas registradas para alumno: ${widget.alumnoId}');
      print('Token usado: ${widget.token.substring(0, 10)}...');

      final response = await http.get(
        Uri.parse('http://172.16.96.35:8000/api/alumnos/${widget.alumnoId}'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${widget.token}',
        },
      );

      print('Status code: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('Datos del alumno: $data');
        
        // Accedemos a los datos anidados
        final alumnoData = data['data'];
        if (alumnoData == null) {
          setState(() {
            errorMessage = 'No se encontraron datos del alumno';
            isLoading = false;
          });
          return;
        }

        // Verificamos que el ID del alumno coincida
        if (alumnoData['id']?.toString() != widget.alumnoId) {
          print('ADVERTENCIA: El ID del alumno no coincide');
          print('ID esperado: ${widget.alumnoId}');
          print('ID recibido: ${alumnoData['id']}');
        }
        
        // Usamos las horas trabajadas directamente del alumno
        if (alumnoData['horas_trabajadas'] != null && alumnoData['horas_trabajadas'].isNotEmpty) {
          final registrosHoras = alumnoData['horas_trabajadas'].map((hora) => {
            'fecha': hora['fecha'],
            'horas': hora['horas'],
            'plan_trabajo': {
              'nombre': 'Plan ${hora['plan_trabajo_id']}',
            },
            'descripcion': 'Horas trabajadas el ${hora['fecha']}',
          }).toList();

          print('Cantidad de registros de horas: ${registrosHoras.length}');
          setState(() {
            horasRegistradas = registrosHoras;
            _agruparPorMes(horasRegistradas);
            print('Horas agrupadas por mes: $horasPorMes');
            isLoading = false;
          });
        } else {
          print('No hay horas trabajadas registradas');
          setState(() {
            errorMessage = 'No hay horas trabajadas registradas para este alumno';
            isLoading = false;
          });
        }
      } else if (response.statusCode == 404) {
        setState(() {
          errorMessage = 'No se encontró el alumno con ID ${widget.alumnoId}';
          isLoading = false;
        });
      } else if (response.statusCode == 401) {
        setState(() {
          errorMessage = 'No autorizado. Por favor, vuelve a iniciar sesión';
          isLoading = false;
        });
      } else {
        final errorData = json.decode(response.body);
        print('Error en la respuesta: $errorData');
        setState(() {
          errorMessage = errorData['message'] ?? 'Error al cargar los datos del alumno';
          isLoading = false;
        });
      }
    } catch (e) {
      print('Error detallado: $e');
      setState(() {
        errorMessage = 'Error de conexión: $e';
        isLoading = false;
      });
    }
  }

  String _formatearFecha(String fecha) {
    try {
      final date = DateTime.parse(fecha);
      return DateFormat('dd/MM/yyyy').format(date);
    } catch (e) {
      return 'Fecha inválida';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Horas Registradas',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF2C3E50),
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
          ),
        ),
      ),
      drawer: DrawerMenu(
        userName: widget.userName,
        userEmail: widget.userEmail,
        alumnoId: widget.alumnoId,
        token: widget.token,
        alumno: widget.alumno,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF2C3E50).withOpacity(0.1),
              const Color(0xFFECF0F1),
            ],
          ),
        ),
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2C3E50)),
                ),
              )
            : errorMessage.isNotEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 48,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          errorMessage,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 16,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : horasRegistradas.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.hourglass_empty,
                              size: 64,
                              color: Color(0xFF2C3E50),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'No hay horas registradas',
                              style: TextStyle(
                                fontSize: 18,
                                color: Color(0xFF2C3E50),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Registra tus horas de trabajo para verlas aquí',
                              style: TextStyle(
                                color: Color(0xFF2C3E50),
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: horasPorMes.length,
                        itemBuilder: (context, index) {
                          final mes = horasPorMes.keys.elementAt(index);
                          final horasDelMes = horasPorMes[mes]!;
                          
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 16.0),
                                child: Text(
                                  mes.toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF2C3E50),
                                  ),
                                ),
                              ),
                              ...horasDelMes.map((hora) => Card(
                                elevation: 4,
                                margin: const EdgeInsets.only(bottom: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(15),
                                    gradient: LinearGradient(
                                      colors: [
                                        const Color(0xFF2C3E50).withOpacity(0.1),
                                        Colors.white,
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Row(
                                              children: [
                                                const Icon(
                                                  Icons.calendar_today,
                                                  color: Color(0xFF3498DB),
                                                  size: 20,
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  _formatearFecha(hora['fecha'] ?? ''),
                                                  style: const TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.bold,
                                                    color: Color(0xFF2C3E50),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 6,
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF3498DB),
                                                borderRadius: BorderRadius.circular(20),
                                              ),
                                              child: Text(
                                                '${hora['horas'] ?? '0'} hrs',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),
                                        if (hora['plan_trabajo'] != null) ...[
                                          const Divider(),
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.work,
                                                color: Color(0xFF3498DB),
                                                size: 20,
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  'Plan: ${hora['plan_trabajo']['nombre'] ?? 'No especificado'}',
                                                  style: const TextStyle(
                                                    fontSize: 16,
                                                    color: Color(0xFF2C3E50),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                        if (hora['descripcion'] != null && hora['descripcion'].isNotEmpty) ...[
                                          const SizedBox(height: 12),
                                          const Divider(),
                                          Row(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              const Icon(
                                                Icons.description,
                                                color: Color(0xFF3498DB),
                                                size: 20,
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  hora['descripcion'],
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                    color: Color(0xFF2C3E50),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              )).toList(),
                            ],
                          );
                        },
                      ),
      ),
    );
  }
}
