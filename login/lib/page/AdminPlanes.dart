import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../src/api_login.dart';

class AdminPlanesScreen extends StatefulWidget {
  final String token;

  const AdminPlanesScreen({Key? key, required this.token}) : super(key: key);

  @override
  _AdminPlanesScreenState createState() => _AdminPlanesScreenState();
}

class _AdminPlanesScreenState extends State<AdminPlanesScreen> {
  final ApiService _apiService = ApiService(client: http.Client());
  List<dynamic> _planes = [];
  bool _isLoading = true;
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _horasController = TextEditingController();
  final _descripcionController = TextEditingController();
  bool _isEditing = false;
  String? _selectedPlanId;

  @override
  void initState() {
    super.initState();
    _cargarPlanes();
  }

  Future<void> _cargarPlanes() async {
    setState(() => _isLoading = true);
    try {
      final response = await _apiService.obtenerPlanesTrabajo(widget.token);
      if (response['success']) {
        setState(() {
          _planes = response['data'];
          _isLoading = false;
        });
      } else {
        _mostrarError(response['message']);
      }
    } catch (e) {
      _mostrarError('Error al cargar los planes: $e');
    }
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje)),
    );
  }

  void _mostrarFormulario({Map<String, dynamic>? plan}) {
    _isEditing = plan != null;
    _selectedPlanId = plan?['id']?.toString();
    _nombreController.text = plan?['nombre']?.toString() ?? '';
    _horasController.text = plan?['horas_requeridas']?.toString() ?? '';
    _descripcionController.text = plan?['descripcion']?.toString() ?? '';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_isEditing ? 'Editar Plan' : 'Nuevo Plan'),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nombreController,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                  validator: (value) =>
                      value?.isEmpty ?? true ? 'El nombre es requerido' : null,
                ),
                TextFormField(
                  controller: _horasController,
                  decoration: const InputDecoration(labelText: 'Horas Requeridas'),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value?.isEmpty ?? true) {
                      return 'Las horas son requeridas';
                    }
                    if (int.tryParse(value!) == null) {
                      return 'Ingrese un número válido';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: _descripcionController,
                  decoration: const InputDecoration(labelText: 'Descripción'),
                  maxLines: 3,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: _guardarPlan,
            child: Text(_isEditing ? 'Actualizar' : 'Crear'),
          ),
        ],
      ),
    );
  }

  Future<void> _guardarPlan() async {
    if (!_formKey.currentState!.validate()) return;

    final plan = {
      'nombre': _nombreController.text,
      'horas_requeridas': int.parse(_horasController.text),
      'descripcion': _descripcionController.text,
    };

    try {
      if (_isEditing) {
        final response = await _apiService.actualizarPlanTrabajo(
          widget.token,
          _selectedPlanId!,
          plan['nombre'] as String,
          plan['horas_requeridas'] as int,
          plan['descripcion'] as String,
        );
        if (response['success']) {
          Navigator.pop(context);
          _cargarPlanes();
          _mostrarError('Plan actualizado exitosamente');
        } else {
          _mostrarError(response['message']);
        }
      } else {
        final response = await _apiService.crearPlanTrabajo(
          widget.token,
          plan['nombre'] as String,
          plan['horas_requeridas'] as int,
          plan['descripcion'] as String,
        );
        if (response['success']) {
          Navigator.pop(context);
          _cargarPlanes();
          _mostrarError('Plan creado exitosamente');
        } else {
          _mostrarError(response['message']);
        }
      }
    } catch (e) {
      _mostrarError('Error: $e');
    }
  }

  Future<void> _eliminarPlan(String id) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Plan'),
        content: const Text('¿Estás seguro de que deseas eliminar este plan?'),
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

    if (confirmado == true) {
      try {
        final response = await _apiService.eliminarPlanTrabajoAdmin(widget.token, id);
        if (response['success']) {
          _cargarPlanes();
          _mostrarError('Plan eliminado exitosamente');
        } else {
          _mostrarError(response['message']);
        }
      } catch (e) {
        _mostrarError('Error al eliminar el plan: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _planes.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.assignment,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No hay planes registrados',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _planes.length,
                  itemBuilder: (context, index) {
                    final plan = _planes[index];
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
                                    Icons.assignment,
                                    color: Color(0xFF2196F3),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    plan['nombre'] ?? 'Sin nombre',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF424242),
                                    ),
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit),
                                      color: const Color(0xFF2196F3),
                                      onPressed: () => _mostrarFormulario(plan: plan),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete),
                                      color: const Color(0xFFF44336),
                                      onPressed: () => _eliminarPlan(plan['id']),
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
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.timer,
                                        color: Color(0xFF2196F3),
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Horas requeridas: ${plan['horas_requeridas'] ?? 0}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w500,
                                          color: Color(0xFF424242),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (plan['descripcion'] != null) ...[
                                    const SizedBox(height: 8),
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Icon(
                                          Icons.description,
                                          color: Color(0xFF2196F3),
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            plan['descripcion'],
                                            style: const TextStyle(
                                              color: Color(0xFF757575),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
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

  @override
  void dispose() {
    _nombreController.dispose();
    _horasController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }
}
