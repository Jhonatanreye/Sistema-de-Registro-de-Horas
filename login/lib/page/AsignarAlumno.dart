import 'package:flutter/material.dart';
import '../src/api_login.dart';
import 'package:http/http.dart' as http;

class AsignarAlumnoScreen extends StatefulWidget {
  static const routeName = '/asignar-alumno';
  final Map<String, dynamic> alumno;
  final String token;

  const AsignarAlumnoScreen({
    Key? key,
    required this.alumno,
    required this.token,
  }) : super(key: key);

  @override
  _AsignarAlumnoScreenState createState() => _AsignarAlumnoScreenState();
}

class _AsignarAlumnoScreenState extends State<AsignarAlumnoScreen> {
  final _apiService = ApiService(client: http.Client());
  late Map<String, dynamic> _alumno;
  late String _token;
  List<dynamic> _departamentos = [];
  List<dynamic> _areas = [];
  List<dynamic> _planesTrabajo = [];
  List<dynamic> _planesAsignados = [];
  String? _selectedDepartamentoId;
  String? _selectedAreaId;
  String? _selectedPlanTrabajo;
  DateTime _fechaInicio = DateTime.now();
  DateTime _fechaFin = DateTime.now().add(const Duration(days: 30));
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _alumno = widget.alumno;
    _token = widget.token;
    _cargarDatos();
    // Inicializar fechas con valores por defecto
    _fechaInicio = DateTime.now();
    _fechaFin = DateTime.now().add(const Duration(days: 30));
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _cargarDatos() async {
    if (_token.isEmpty) {
      setState(() {
        _errorMessage = 'Token no válido';
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final departamentos = await _apiService.obtenerDepartamentos(_token);
      final areas = await _apiService.obtenerAreas(_token);
      final planes = await _apiService.obtenerPlanesTrabajo(_token);
      final planesAlumno = await _apiService.obtenerPlanesAlumno(_alumno['id'].toString(), _token);

      if (mounted) {
        setState(() {
          if (departamentos['success']) {
            _departamentos = departamentos['data'] as List;
            if (_alumno['departamento_id'] != null) {
              _selectedDepartamentoId = _alumno['departamento_id'].toString();
            }
          }
          if (areas['success']) {
            _areas = areas['data'] as List;
            if (_alumno['area_id'] != null) {
              _selectedAreaId = _alumno['area_id'].toString();
            }
          }
          if (planes['success']) {
            _planesTrabajo = planes['data'] as List;
          }
          if (planesAlumno['success']) {
            _planesAsignados = planesAlumno['data'] as List;
            if (_planesAsignados.isNotEmpty) {
              _selectedPlanTrabajo = _planesAsignados.first['id'].toString();
              if (_planesAsignados.first['pivot'] != null) {
                if (_planesAsignados.first['pivot']['fecha_inicio'] != null) {
                  _fechaInicio = DateTime.parse(_planesAsignados.first['pivot']['fecha_inicio']);
                }
                if (_planesAsignados.first['pivot']['fecha_fin'] != null) {
                  _fechaFin = DateTime.parse(_planesAsignados.first['pivot']['fecha_fin']);
                }
              }
            }
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error al cargar los datos: ${e.toString()}';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _guardarAsignacion() async {
    if (_selectedDepartamentoId == null || _selectedAreaId == null) {
      setState(() {
        _errorMessage = 'Por favor selecciona un departamento y un área';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      print('Iniciando asignación...');
      print('Departamento seleccionado: $_selectedDepartamentoId');
      print('Área seleccionada: $_selectedAreaId');
      print('Plan de trabajo seleccionado: $_selectedPlanTrabajo');
      print('Fecha inicio: ${_fechaInicio.toIso8601String()}');
      print('Fecha fin: ${_fechaFin.toIso8601String()}');

      // Si se está actualizando el mismo plan, solo actualizamos las fechas
      if (_planesAsignados.isNotEmpty && 
          _selectedPlanTrabajo == _planesAsignados.first['id'].toString()) {
        print('Actualizando fechas del plan actual...');
        final responseFechas = await _apiService.actualizarFechasPlan(
          _token,
          _selectedPlanTrabajo!,
          _alumno['id'].toString(),
          _fechaInicio.toIso8601String(),
          _fechaFin.toIso8601String(),
        );

        if (responseFechas['success']) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Fechas actualizadas con éxito'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
          return;
        } else {
          setState(() {
            _errorMessage = responseFechas['message'] ?? 'Error al actualizar las fechas';
            _isLoading = false;
          });
          return;
        }
      }

      // Si hay un plan asignado y se seleccionó uno diferente
      if (_planesAsignados.isNotEmpty && 
          _selectedPlanTrabajo != null && 
          _selectedPlanTrabajo != _planesAsignados.first['id'].toString()) {
        print('Cambiando de plan...');
        
        // Primero desasignamos el plan actual
        print('Desasignando plan actual...');
        final responseDesasignar = await _apiService.desasignarPlanTrabajo(
          _token,
          _planesAsignados.first['id'].toString(),
          _alumno['id'].toString(),
        );

        if (!responseDesasignar['success']) {
          print('Error al desasignar el plan actual: ${responseDesasignar['message']}');
          setState(() {
            _errorMessage = responseDesasignar['message'] ?? 'Error al desasignar el plan actual';
            _isLoading = false;
          });
          return;
        }

        // Luego asignamos el nuevo plan
        print('Asignando nuevo plan...');
        final responseNuevoPlan = await _apiService.asignarAlumno(
          _token,
          _alumno['id'],
          _selectedDepartamentoId!,
          _selectedAreaId!,
          _selectedPlanTrabajo!,
          _fechaInicio.toIso8601String(),
          _fechaFin.toIso8601String(),
        );

        if (responseNuevoPlan['success']) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Plan actualizado con éxito'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
          return;
        } else {
          setState(() {
            _errorMessage = responseNuevoPlan['message'] ?? 'Error al asignar el nuevo plan';
            _isLoading = false;
          });
          return;
        }
      }

      // Asignar departamento, área y plan de trabajo (para nuevos planes)
      final responseDepartamento = await _apiService.asignarAlumno(
        _token,
        _alumno['id'],
        _selectedDepartamentoId!,
        _selectedAreaId!,
        _selectedPlanTrabajo ?? '',
        _fechaInicio.toIso8601String(),
        _fechaFin.toIso8601String(),
      );

      if (mounted) {
        if (responseDepartamento['success']) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Asignación realizada con éxito'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
        } else {
          setState(() {
            _errorMessage = responseDepartamento['message'] ?? 'Error al guardar la asignación';
            _isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_errorMessage),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error: ${e.toString()}';
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_errorMessage),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _formatearFecha(DateTime fecha) {
    return '${fecha.day.toString().padLeft(2, '0')}/${fecha.month.toString().padLeft(2, '0')}/${fecha.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Asignar Alumno'),
        backgroundColor: const Color(0xFF2196F3),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2196F3).withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.person,
                                  color: Color(0xFF2196F3),
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${_alumno['nombre']} ${_alumno['apellido_paterno']} ${_alumno['apellido_materno']}',
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF424242),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Matrícula: ${_alumno['matricula']}',
                                      style: const TextStyle(
                                        color: Color(0xFF757575),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (_planesAsignados.isNotEmpty) ...[
                    const Text(
                      'Plan de Trabajo Actual',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF424242),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2196F3).withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.assignment,
                                    color: Color(0xFF2196F3),
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    _planesAsignados.first['nombre'],
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF424242),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFAFAFA),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.calendar_today,
                                        color: Color(0xFF2196F3),
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Fecha de inicio: ${_planesAsignados.first['pivot']?['fecha_inicio'] != null ? _formatearFecha(DateTime.parse(_planesAsignados.first['pivot']['fecha_inicio'])) : 'No definida'}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w500,
                                          color: Color(0xFF424242),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.calendar_today,
                                        color: Color(0xFF2196F3),
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Fecha de fin: ${_planesAsignados.first['pivot']?['fecha_fin'] != null ? _formatearFecha(DateTime.parse(_planesAsignados.first['pivot']['fecha_fin'])) : 'No definida'}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w500,
                                          color: Color(0xFF424242),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                  const Text(
                    'Departamento',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF424242),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: DropdownButtonFormField<String>(
                        value: _selectedDepartamentoId,
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        items: _departamentos.map((departamento) {
                          return DropdownMenuItem<String>(
                            value: departamento['id'].toString(),
                            child: Text(departamento['nombre']),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedDepartamentoId = value;
                            _selectedAreaId = null;
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Área',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF424242),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: DropdownButtonFormField<String>(
                        value: _selectedAreaId,
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        items: _areas
                            .where((area) =>
                                area['departamento_id'].toString() == _selectedDepartamentoId)
                            .map((area) {
                          return DropdownMenuItem<String>(
                            value: area['id'].toString(),
                            child: Text(area['nombre']),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedAreaId = value;
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Plan de Trabajo',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF424242),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: DropdownButtonFormField<String>(
                        value: _selectedPlanTrabajo,
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        items: _planesTrabajo.map((plan) {
                          return DropdownMenuItem<String>(
                            value: plan['id'].toString(),
                            child: Text(plan['nombre']),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedPlanTrabajo = value;
                          });
                        },
                      ),
                    ),
                  ),
                  if (_selectedPlanTrabajo != null) ...[
                    const SizedBox(height: 16),
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Fechas del Plan',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF424242),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Fecha de Inicio',
                                        style: TextStyle(
                                          color: Color(0xFF757575),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      InkWell(
                                        onTap: () async {
                                          final fecha = await showDatePicker(
                                            context: context,
                                            initialDate: _fechaInicio,
                                            firstDate: DateTime.now(),
                                            lastDate: DateTime.now().add(const Duration(days: 365)),
                                          );
                                          if (fecha != null) {
                                            setState(() {
                                              _fechaInicio = fecha;
                                              // Asegurar que la fecha fin no sea anterior a la fecha inicio
                                              if (_fechaFin.isBefore(_fechaInicio)) {
                                                _fechaFin = _fechaInicio.add(const Duration(days: 30));
                                              }
                                            });
                                          }
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            border: Border.all(color: Colors.grey[300]!),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Row(
                                            children: [
                                              const Icon(
                                                Icons.calendar_today,
                                                color: Color(0xFF2196F3),
                                                size: 20,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                '${_fechaInicio.day}/${_fechaInicio.month}/${_fechaInicio.year}',
                                                style: const TextStyle(
                                                  color: Color(0xFF424242),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Fecha de Fin',
                                        style: TextStyle(
                                          color: Color(0xFF757575),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      InkWell(
                                        onTap: () async {
                                          final fecha = await showDatePicker(
                                            context: context,
                                            initialDate: _fechaFin,
                                            firstDate: _fechaInicio,
                                            lastDate: DateTime.now().add(const Duration(days: 365)),
                                          );
                                          if (fecha != null) {
                                            setState(() {
                                              _fechaFin = fecha;
                                            });
                                          }
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            border: Border.all(color: Colors.grey[300]!),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Row(
                                            children: [
                                              const Icon(
                                                Icons.calendar_today,
                                                color: Color(0xFF2196F3),
                                                size: 20,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                '${_fechaFin.day}/${_fechaFin.month}/${_fechaFin.year}',
                                                style: const TextStyle(
                                                  color: Color(0xFF424242),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  if (_planesAsignados.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2196F3).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline,
                            color: Color(0xFF2196F3),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'El alumno ya tiene un plan de trabajo asignado. Selecciona un nuevo plan para cambiarlo.',
                              style: const TextStyle(
                                color: Color(0xFF2196F3),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (_errorMessage.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF44336).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Color(0xFFF44336),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorMessage,
                              style: const TextStyle(
                                color: Color(0xFFF44336),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _guardarAsignacion,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2196F3),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              'Guardar Asignación',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white,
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