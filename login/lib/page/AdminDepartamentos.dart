import 'package:flutter/material.dart';
import '../src/api_login.dart';
import 'package:http/http.dart' as http;
import 'AlumnosDepartamento.dart';

class AdminDepartamentosScreen extends StatefulWidget {
  static const routeName = '/admin-departamentos';
  final String token;

  const AdminDepartamentosScreen({Key? key, required this.token}) : super(key: key);

  @override
  _AdminDepartamentosScreenState createState() => _AdminDepartamentosScreenState();
}

class _AdminDepartamentosScreenState extends State<AdminDepartamentosScreen> {
  final _apiService = ApiService(client: http.Client());
  List<Map<String, dynamic>> _departamentos = [];
  bool _isLoading = true;
  String? _error;
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cargarDepartamentos();
  }

  @override
  void dispose() {
    _nombreController.dispose();
    super.dispose();
  }

  Future<void> _cargarDepartamentos() async {
    setState(() => _isLoading = true);
    
    final result = await _apiService.obtenerDepartamentos(widget.token);
    
    setState(() {
      if (result['success']) {
        _departamentos = List<Map<String, dynamic>>.from(result['data']);
        _error = null;
      } else {
        _error = result['message'];
        _departamentos = [];
      }
      _isLoading = false;
    });
  }

  Future<void> _crearDepartamento() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final result = await _apiService.crearDepartamento(
      widget.token,
      _nombreController.text.trim(),
    );

    if (result['success']) {
      _nombreController.clear();
      Navigator.of(context).pop(); // Cerrar el diálogo
      _cargarDepartamentos(); // Recargar la lista
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Departamento creado exitosamente')),
      );
    } else {
      setState(() {
        _error = result['message'];
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'])),
      );
    }
  }

  Future<void> _editarDepartamento(Map<String, dynamic> departamento) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final result = await _apiService.actualizarDepartamento(
      widget.token,
      departamento['id'].toString(),
      _nombreController.text.trim(),
    );

    if (result['success']) {
      _nombreController.clear();
      Navigator.of(context).pop(); // Cerrar el diálogo
      _cargarDepartamentos(); // Recargar la lista
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Departamento actualizado exitosamente')),
      );
    } else {
      setState(() {
        _error = result['message'];
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'])),
      );
    }
  }

  Future<void> _eliminarDepartamento(String id) async {
    setState(() => _isLoading = true);

    final result = await _apiService.eliminarDepartamento(widget.token, id);

    if (result['success']) {
      Navigator.of(context).pop(); // Cerrar el diálogo de confirmación
      _cargarDepartamentos(); // Recargar la lista
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Departamento eliminado exitosamente')),
      );
    } else {
      setState(() {
        _error = result['message'];
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'])),
      );
    }
  }

  void _mostrarDialogoCrear() {
    _nombreController.clear();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Crear Departamento'),
        content: Form(
          key: _formKey,
          child: TextFormField(
            controller: _nombreController,
            decoration: const InputDecoration(
              labelText: 'Nombre del Departamento',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Por favor ingrese un nombre';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: _crearDepartamento,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2196F3),
            ),
            child: const Text('Crear'),
          ),
        ],
      ),
    );
  }

  void _mostrarDialogoEditar(Map<String, dynamic> departamento) {
    _nombreController.text = departamento['nombre'];
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar Departamento'),
        content: Form(
          key: _formKey,
          child: TextFormField(
            controller: _nombreController,
            decoration: const InputDecoration(
              labelText: 'Nombre del Departamento',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Por favor ingrese un nombre';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => _editarDepartamento(departamento),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2196F3),
            ),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _mostrarDialogoEliminar(Map<String, dynamic> departamento) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Departamento'),
        content: Text('¿Está seguro que desea eliminar el departamento "${departamento['nombre']}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => _eliminarDepartamento(departamento['id'].toString()),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF44336),
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _error!,
                        style: const TextStyle(color: Color(0xFFF44336)),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _cargarDepartamentos,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2196F3),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                )
              : _departamentos.isEmpty
                  ? const Center(
                      child: Text(
                        'No hay departamentos registrados',
                        style: TextStyle(
                          fontSize: 18,
                          color: Color(0xFF757575),
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _departamentos.length,
                      padding: const EdgeInsets.all(16),
                      itemBuilder: (context, index) {
                        final departamento = _departamentos[index];
                        return Card(
                          elevation: 4,
                          margin: const EdgeInsets.only(bottom: 16),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(16),
                            leading: const CircleAvatar(
                              backgroundColor: Color(0xFF2196F3),
                              child: Icon(
                                Icons.business,
                                color: Colors.white,
                              ),
                            ),
                            title: Text(
                              departamento['nombre'],
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              'ID: ${departamento['id']}',
                              style: const TextStyle(color: Color(0xFF757575)),
                            ),
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                AlumnosDepartamentoScreen.routeName,
                                arguments: {
                                  'departamento': departamento,
                                  'token': widget.token,
                                },
                              );
                            },
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit),
                                  color: const Color(0xFF2196F3),
                                  onPressed: () => _mostrarDialogoEditar(departamento),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete),
                                  color: const Color(0xFFF44336),
                                  onPressed: () => _mostrarDialogoEliminar(departamento),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
      floatingActionButton: FloatingActionButton(
        onPressed: _mostrarDialogoCrear,
        backgroundColor: const Color(0xFF2196F3),
        child: const Icon(Icons.add),
      ),
    );
  }
} 