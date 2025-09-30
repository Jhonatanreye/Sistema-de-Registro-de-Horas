import 'package:flutter/material.dart';
import '../src/api_login.dart';
import 'package:http/http.dart' as http;
import 'AsignarAlumno.dart';

class AdminAlumnosScreen extends StatefulWidget {
  static const routeName = '/admin-alumnos';
  final String token;

  const AdminAlumnosScreen({Key? key, required this.token}) : super(key: key);

  @override
  _AdminAlumnosScreenState createState() => _AdminAlumnosScreenState();
}

class _AdminAlumnosScreenState extends State<AdminAlumnosScreen> {
  final _apiService = ApiService(client: http.Client());
  List<dynamic> _alumnos = [];
  List<dynamic> _alumnosFiltrados = [];
  bool _isLoading = true;
  String _errorMessage = '';
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _apellidoPaternoController = TextEditingController();
  final _apellidoMaternoController = TextEditingController();
  final _matriculaController = TextEditingController();
  final _carreraController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _searchController = TextEditingController();
  String? _selectedAlumnoId;
  String? _selectedCarrera;
  bool _isEditing = false;

  // Lista de carreras disponibles
  final List<String> _carreras = [
    'Gastronomía',
    'Ciencias de la educación',
    'Psicología',
    'Diseño gráfico',
    'Teología',
    'Ingeniería en Sistemas Computacionales',
    'Nutrición',
    'Enfermería',
    'Entrenamiento Deportivo',
  ];

  void _filtrarAlumnos(String query) {
    if (query.isEmpty) {
      setState(() {
        _alumnosFiltrados = _alumnos;
      });
      return;
    }

    final queryLower = query.toLowerCase();
    setState(() {
      _alumnosFiltrados = _alumnos.where((alumno) {
        final nombreCompleto = '${alumno['nombre']} ${alumno['apellido_paterno']} ${alumno['apellido_materno']}'.toLowerCase();
        final matricula = alumno['matricula']?.toString().toLowerCase() ?? '';
        return nombreCompleto.contains(queryLower) || matricula.contains(queryLower);
      }).toList();
    });
  }

  @override
  void initState() {
    super.initState();
    _cargarAlumnos();
    _searchController.addListener(() {
      _filtrarAlumnos(_searchController.text);
    });
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _apellidoPaternoController.dispose();
    _apellidoMaternoController.dispose();
    _matriculaController.dispose();
    _carreraController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _cargarAlumnos() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final response = await _apiService.obtenerAlumnos(widget.token);

      if (mounted) {
        if (response['success']) {
          setState(() {
            _alumnos = response['data'] ?? [];
            _alumnosFiltrados = _alumnos;
            _isLoading = false;
          });
        } else {
          setState(() {
            _errorMessage = response['message'];
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error de conexión: ${e.toString()}';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _crearAlumno() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final response = await _apiService.crearAlumno(
        token: widget.token,
        nombre: _nombreController.text,
        apellidoPaterno: _apellidoPaternoController.text,
        apellidoMaterno: _apellidoMaternoController.text,
        matricula: _matriculaController.text,
        carrera: _carreraController.text,
        email: _emailController.text,
        password: _passwordController.text,
      );

      if (mounted) {
        if (response['success']) {
          _limpiarFormulario();
          _cargarAlumnos();
          Navigator.pop(context);
        } else {
          setState(() {
            _errorMessage = response['message'];
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error: ${e.toString()}';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _actualizarAlumno() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final response = await _apiService.actualizarAlumno(
        token: widget.token,
        id: _selectedAlumnoId!,
        nombre: _nombreController.text,
        apellidoPaterno: _apellidoPaternoController.text,
        apellidoMaterno: _apellidoMaternoController.text,
        matricula: _matriculaController.text,
        carrera: _carreraController.text,
        email: _emailController.text,
      );

      if (mounted) {
        if (response['success']) {
          _limpiarFormulario();
          _cargarAlumnos();
          Navigator.pop(context);
        } else {
          setState(() {
            _errorMessage = response['message'];
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error: ${e.toString()}';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _eliminarAlumno(dynamic id) async {
    final confirmacion = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content:
            const Text('¿Estás seguro de que deseas eliminar este alumno?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmacion != true) return;

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final response =
          await _apiService.eliminarAlumno(widget.token, id.toString());

      if (mounted) {
        if (response['success']) {
          _cargarAlumnos();
        } else {
          String mensaje = response['message'];
          // Verificar si el error es por registros asociados
          if (mensaje.toLowerCase().contains('registros asociados') ||
              mensaje.toLowerCase().contains('foreign key constraint')) {
            mensaje =
                'No se puede eliminar este alumno porque tiene registros asociados (horas trabajadas o planes de trabajo).\n\n'
                'Para eliminar el alumno, primero debe eliminar todos sus registros asociados.';
          }
          setState(() {
            _errorMessage = mensaje;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error: ${e.toString()}';
          _isLoading = false;
        });
      }
    }
  }

  void _limpiarFormulario() {
    _nombreController.clear();
    _apellidoPaternoController.clear();
    _apellidoMaternoController.clear();
    _matriculaController.clear();
    _carreraController.clear();
    _emailController.clear();
    _passwordController.clear();
    _selectedAlumnoId = null;
    _selectedCarrera = null;
    _isEditing = false;
  }

  void _mostrarFormulario({Map<String, dynamic>? alumno}) {
    _isEditing = alumno != null;
    _selectedAlumnoId = alumno?['id']?.toString();
    _nombreController.text = alumno?['nombre'] ?? '';
    _apellidoPaternoController.text = alumno?['apellido_paterno'] ?? '';
    _apellidoMaternoController.text = alumno?['apellido_materno'] ?? '';
    _matriculaController.text = alumno?['matricula'] ?? '';
    _selectedCarrera = alumno?['carrera'] ?? null;
    _emailController.text = alumno?['email'] ??
        alumno?['user']?['email'] ??
        alumno?['data']?['email'] ??
        alumno?['data']?['user']?['email'] ??
        '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _isEditing ? 'Editar Alumno' : 'Nuevo Alumno',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nombreController,
                    decoration: const InputDecoration(
                      labelText: 'Nombre',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor ingrese el nombre';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _apellidoPaternoController,
                    decoration: const InputDecoration(
                      labelText: 'Apellido Paterno',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor ingrese el apellido paterno';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _apellidoMaternoController,
                    decoration: const InputDecoration(
                      labelText: 'Apellido Materno',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor ingrese el apellido materno';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _matriculaController,
                    decoration: const InputDecoration(
                      labelText: 'Matrícula',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor ingrese la matrícula';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _carreras.contains(_selectedCarrera)
                        ? _selectedCarrera
                        : null,
                    decoration: const InputDecoration(
                      labelText: 'Carrera',
                      border: OutlineInputBorder(),
                    ),
                    items: _carreras.map((carrera) {
                      return DropdownMenuItem<String>(
                        value: carrera,
                        child: Text(carrera),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedCarrera = value;
                        _carreraController.text = value ?? '';
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor seleccione una carrera';
                      }
                      return null;
                    },
                  ),
                  if (!_isEditing) ...[
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _emailController,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Por favor ingrese el email';
                        }
                        if (!value.contains('@')) {
                          return 'Por favor ingrese un email válido';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _passwordController,
                      decoration: const InputDecoration(
                        labelText: 'Contraseña',
                        border: OutlineInputBorder(),
                      ),
                      obscureText: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Por favor ingrese la contraseña';
                        }
                        if (value.length < 8) {
                          return 'La contraseña debe tener al menos 8 caracteres';
                        }
                        return null;
                      },
                    ),
                  ],
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _isEditing ? _actualizarAlumno : _crearAlumno,
                    child: Text(_isEditing ? 'Actualizar' : 'Crear'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _asignarAlumno(Map<String, dynamic> alumno) async {
    final result = await Navigator.pushNamed(
      context,
      AsignarAlumnoScreen.routeName,
      arguments: {
        'alumno': alumno,
        'token': widget.token,
      },
    );

    if (result == true) {
      _cargarAlumnos();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                        onPressed: _cargarAlumnos,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2196F3),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          labelText: 'Buscar alumno',
                          hintText: 'Nombre, apellidos o matrícula',
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      ),
                    ),
                    Expanded(
                      child: _alumnosFiltrados.isEmpty
                          ? const Center(
                              child: Text(
                                'No se encontraron alumnos',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Color(0xFF757575),
                                ),
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: _alumnosFiltrados.length,
                              itemBuilder: (context, index) {
                                final alumno = _alumnosFiltrados[index];
                                return Card(
                                  elevation: 4,
                                  margin: const EdgeInsets.only(bottom: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: InkWell(
                                    onTap: () => _asignarAlumno(alumno),
                                    borderRadius: BorderRadius.circular(15),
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
                                                  color: const Color(0xFF2196F3)
                                                      .withOpacity(0.1),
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
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      '${alumno['nombre']} ${alumno['apellido_paterno']} ${alumno['apellido_materno']}',
                                                      style: const TextStyle(
                                                        fontSize: 18,
                                                        fontWeight: FontWeight.bold,
                                                        color: Color(0xFF424242),
                                                      ),
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      'Matrícula: ${alumno['matricula']}',
                                                      style: const TextStyle(
                                                        color: Color(0xFF757575),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  IconButton(
                                                    icon: Container(
                                                      padding: const EdgeInsets.all(8),
                                                      decoration: BoxDecoration(
                                                        color: const Color(0xFF2196F3)
                                                            .withOpacity(0.1),
                                                        shape: BoxShape.circle,
                                                      ),
                                                      child: const Icon(
                                                        Icons.edit,
                                                        color: Color(0xFF2196F3),
                                                        size: 20,
                                                      ),
                                                    ),
                                                    onPressed: () => _mostrarFormulario(
                                                        alumno: alumno),
                                                  ),
                                                  IconButton(
                                                    icon: Container(
                                                      padding: const EdgeInsets.all(8),
                                                      decoration: BoxDecoration(
                                                        color: const Color(0xFFF44336)
                                                            .withOpacity(0.1),
                                                        shape: BoxShape.circle,
                                                      ),
                                                      child: const Icon(
                                                        Icons.delete,
                                                        color: Color(0xFFF44336),
                                                        size: 20,
                                                      ),
                                                    ),
                                                    onPressed: () =>
                                                        _eliminarAlumno(alumno['id']),
                                                  ),
                                                ],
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
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Carrera: ${alumno['carrera']}',
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w500,
                                                    color: Color(0xFF424242),
                                                  ),
                                                ),
                                                const SizedBox(height: 8),
                                                Text(
                                                  'Departamento: ${alumno['departamento']?['nombre'] ?? 'No asignado'}',
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w500,
                                                    color: Color(0xFF424242),
                                                  ),
                                                ),
                                                const SizedBox(height: 8),
                                                Text(
                                                  'Área: ${alumno['area']?['nombre'] ?? 'No asignada'}',
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w500,
                                                    color: Color(0xFF424242),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _mostrarFormulario(),
        backgroundColor: const Color(0xFF2196F3),
        child: const Icon(Icons.add),
      ),
    );
  }
}
