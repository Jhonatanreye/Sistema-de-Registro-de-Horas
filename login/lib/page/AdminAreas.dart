import 'package:flutter/material.dart';
import '../src/api_login.dart';
import 'package:http/http.dart' as http;

class AdminAreasScreen extends StatefulWidget {
  static const routeName = '/admin-areas';
  final String token;

  const AdminAreasScreen({Key? key, required this.token}) : super(key: key);

  @override
  _AdminAreasScreenState createState() => _AdminAreasScreenState();
}

class _AdminAreasScreenState extends State<AdminAreasScreen> {
  final _apiService = ApiService(client: http.Client());
  List<dynamic> _areas = [];
  List<dynamic> _departamentos = [];
  bool _isLoading = true;
  String _errorMessage = '';
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  String? _selectedDepartamentoId;
  String? _selectedAreaId;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  @override
  void dispose() {
    _nombreController.dispose();
    super.dispose();
  }

  Future<void> _cargarDatos() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final responseAreas = await _apiService.obtenerAreas(widget.token);
      final responseDepartamentos = await _apiService.obtenerDepartamentos(widget.token);

      if (mounted) {
        if (responseAreas['success'] && responseDepartamentos['success']) {
          setState(() {
            _areas = responseAreas['data'] ?? [];
            _departamentos = responseDepartamentos['data'] ?? [];
            _isLoading = false;
          });
        } else {
          setState(() {
            _errorMessage = responseAreas['message'] ?? responseDepartamentos['message'];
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

  Future<void> _crearArea() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDepartamentoId == null) {
      setState(() {
        _errorMessage = 'Por favor seleccione un departamento';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final response = await _apiService.crearArea(
        widget.token,
        _nombreController.text,
        _selectedDepartamentoId!,
      );

      if (mounted) {
        if (response['success']) {
          _nombreController.clear();
          _selectedDepartamentoId = null;
          _cargarDatos();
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

  Future<void> _actualizarArea() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDepartamentoId == null) {
      setState(() {
        _errorMessage = 'Por favor seleccione un departamento';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final response = await _apiService.actualizarArea(
        widget.token,
        _selectedAreaId!,
        _nombreController.text,
        _selectedDepartamentoId!,
      );

      if (mounted) {
        if (response['success']) {
          _nombreController.clear();
          _selectedDepartamentoId = null;
          _cargarDatos();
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

  Future<void> _eliminarArea(dynamic id) async {
    final confirmacion = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: const Text('¿Estás seguro de que deseas eliminar esta área?'),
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
      final response = await _apiService.eliminarArea(widget.token, id.toString());

      if (mounted) {
        if (response['success']) {
          _cargarDatos();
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

  void _mostrarFormulario({Map<String, dynamic>? area}) {
    _isEditing = area != null;
    _selectedAreaId = area?['id']?.toString();
    _nombreController.text = area?['nombre'] ?? '';
    _selectedDepartamentoId = area?['departamento_id']?.toString();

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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _isEditing ? 'Editar Área' : 'Nueva Área',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nombreController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del Área',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingrese el nombre del área';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedDepartamentoId,
                  decoration: const InputDecoration(
                    labelText: 'Departamento',
                    border: OutlineInputBorder(),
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
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor seleccione un departamento';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _isEditing ? _actualizarArea : _crearArea,
                  child: Text(_isEditing ? 'Actualizar' : 'Crear'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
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
                        onPressed: _cargarDatos,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2196F3),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                )
              : _areas.isEmpty
                  ? const Center(
                      child: Text(
                        'No hay áreas registradas',
                        style: TextStyle(
                          fontSize: 18,
                          color: Color(0xFF757575),
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _areas.length,
                      itemBuilder: (context, index) {
                        final area = _areas[index];
                        return Card(
                          elevation: 4,
                          margin: const EdgeInsets.only(bottom: 16),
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
                                        Icons.category,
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
                                            area['nombre'],
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF424242),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'ID: ${area['id']}',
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
                                              color: const Color(0xFF2196F3).withOpacity(0.1),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.edit,
                                              color: Color(0xFF2196F3),
                                              size: 20,
                                            ),
                                          ),
                                          onPressed: () => _mostrarFormulario(area: area),
                                        ),
                                        IconButton(
                                          icon: Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF44336).withOpacity(0.1),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.delete,
                                              color: Color(0xFFF44336),
                                              size: 20,
                                            ),
                                          ),
                                          onPressed: () => _eliminarArea(area['id']),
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
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.business,
                                        color: Color(0xFF2196F3),
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Departamento: ${area['departamento']?['nombre'] ?? 'No asignado'}',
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
                        );
                      },
                    ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _mostrarFormulario(),
        backgroundColor: const Color(0xFF2196F3),
        child: const Icon(Icons.add),
      ),
    );
  }
} 