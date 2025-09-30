import 'package:flutter/material.dart';
import '../src/api_login.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'DrawerMenu.dart';

class RegistrarHorasScreen extends StatefulWidget {
  static const routeName = '/registrar-horas';
  final String alumnoId;
  final String token;
  final String? userName;
  final String? userEmail;
  final Map<String, dynamic>? alumno;

  const RegistrarHorasScreen({
    Key? key,
    required this.alumnoId,
    required this.token,
    this.userName,
    this.userEmail,
    this.alumno,
  }) : super(key: key);

  @override
  _RegistrarHorasScreenState createState() => _RegistrarHorasScreenState();
}

class _RegistrarHorasScreenState extends State<RegistrarHorasScreen> {
  final _formKey = GlobalKey<FormState>();
  final _apiService = ApiService(client: http.Client());
  String? _selectedPlanId;
  double _horas = 0;
  DateTime _fecha = DateTime.now();
  bool _isLoading = false;
  String? _errorMessage;
  List<dynamic> _planesTrabajo = [];

  @override
  void initState() {
    super.initState();
    _cargarPlanesTrabajo();
  }

  Future<void> _cargarPlanesTrabajo() async {
    try {
      final response = await _apiService.obtenerPlanesAlumnoConDepartamento(
        widget.alumnoId,
        widget.token,
      );

      if (response['success'] && mounted) {
        setState(() {
          _planesTrabajo = response['data'] ?? [];
          if (_planesTrabajo.isNotEmpty) {
            _selectedPlanId = _planesTrabajo[0]['id'].toString();
          }
        });
      }
    } catch (e) {
      print('Error al cargar planes de trabajo: $e');
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.blue.shade700,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _fecha) {
      setState(() {
        _fecha = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Registrar Horas',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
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
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Información del plan de trabajo
                  if (_planesTrabajo.isNotEmpty) ...[
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF2C3E50).withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Plan de Trabajo Actual',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2C3E50),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                const Icon(Icons.assignment, color: Color(0xFF3498DB)),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _planesTrabajo[0]['nombre'] ?? 'Plan no asignado',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF2C3E50),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.timer, color: Color(0xFF3498DB)),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Horas requeridas: ${_planesTrabajo[0]['horas_requeridas'] ?? '0'}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: Color(0xFF2C3E50),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.check_circle, color: Color(0xFF3498DB)),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Horas completadas: ${_planesTrabajo[0]['pivot']?['horas_completadas'] ?? '0'}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: Color(0xFF2C3E50),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Tarjeta de fecha
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF2C3E50).withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3498DB).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.calendar_today,
                          color: Color(0xFF3498DB),
                        ),
                      ),
                      title: const Text(
                        'Fecha',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2C3E50),
                        ),
                      ),
                      subtitle: Text(
                        DateFormat('dd/MM/yyyy').format(_fecha),
                        style: const TextStyle(
                          fontSize: 16,
                          color: Color(0xFF2C3E50),
                        ),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.edit, color: Color(0xFF18BC9C)),
                        onPressed: () => _selectDate(context),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Campo de horas
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF2C3E50).withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: TextFormField(
                      decoration: InputDecoration(
                        labelText: 'Horas',
                        labelStyle: const TextStyle(color: Color(0xFF2C3E50)),
                        prefixIcon: Container(
                          padding: const EdgeInsets.all(8),
                          child: const Icon(
                            Icons.timer,
                            color: Color(0xFF3498DB),
                          ),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Por favor ingrese las horas';
                        }
                        final horas = double.tryParse(value);
                        if (horas == null || horas <= 0) {
                          return 'Las horas deben ser mayores a 0';
                        }
                        return null;
                      },
                      onSaved: (value) {
                        _horas = double.parse(value!);
                      },
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Botón de registrar
                  Container(
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF3498DB).withOpacity(0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _registrarHoras,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3498DB),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(Icons.save, color: Colors.white),
                                SizedBox(width: 8),
                                Text(
                                  'Registrar Horas',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                  if (_errorMessage != null)
                    Container(
                      margin: const EdgeInsets.only(top: 20),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.red.shade200),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline, color: Colors.red),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _registrarHoras() async {
    if (!_formKey.currentState!.validate()) return;

    _formKey.currentState!.save();
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      if (_selectedPlanId == null || _selectedPlanId!.isEmpty) {
        setState(() {
          _errorMessage = 'No hay plan de trabajo asignado';
        });
        return;
      }

      final response = await _apiService.registrarHoras(
        alumnoId: widget.alumnoId,
        planTrabajoId: _selectedPlanId!,
        horas: _horas,
        fecha: _fecha,
        token: widget.token,
      );

      if (response['success']) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Horas registradas exitosamente'),
              backgroundColor: Color(0xFF0da486),
            ),
          );
          
          if (widget.alumnoId.isEmpty || widget.token.isEmpty) {
            print('Error: Datos de usuario incompletos al regresar al inicio');
            return;
          }

          final userData = {
            'name': widget.userName,
            'email': widget.userEmail,
            'token': widget.token,
            'alumno': widget.alumno,
            'id': widget.alumnoId,
          };

          print('Navegando a inicio con datos: $userData');

          Navigator.pushReplacementNamed(
            context,
            '/welcome',
            arguments: {
              'userData': userData,
            },
          );
        }
      } else {
        setState(() {
          _errorMessage = response['message'];
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error al registrar las horas: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
} 