import 'package:flutter/material.dart';
import '../src/api_login.dart';
import 'package:http/http.dart' as http;

class AlumnosDepartamentoScreen extends StatefulWidget {
  static const routeName = '/alumnos-departamento';
  final Map<String, dynamic> departamento;
  final String token;

  const AlumnosDepartamentoScreen({
    Key? key,
    required this.departamento,
    required this.token,
  }) : super(key: key);

  @override
  _AlumnosDepartamentoScreenState createState() => _AlumnosDepartamentoScreenState();
}

class _AlumnosDepartamentoScreenState extends State<AlumnosDepartamentoScreen> {
  final _apiService = ApiService(client: http.Client());
  List<dynamic> _alumnos = [];
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _cargarAlumnos();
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
          // Filtrar alumnos por departamento
          final alumnosFiltrados = (response['data'] as List).where((alumno) {
            return alumno['departamento_id']?.toString() == widget.departamento['id'].toString();
          }).toList();

          setState(() {
            _alumnos = alumnosFiltrados;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Alumnos de ${widget.departamento['nombre']}'),
        backgroundColor: const Color(0xFF2196F3),
        iconTheme: const IconThemeData(color: Colors.white),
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
                        onPressed: _cargarAlumnos,
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                )
              : _alumnos.isEmpty
                  ? const Center(
                      child: Text(
                        'No hay alumnos en este departamento',
                        style: TextStyle(
                          fontSize: 18,
                          color: Color(0xFF757575),
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _alumnos.length,
                      itemBuilder: (context, index) {
                        final alumno = _alumnos[index];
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
                                      Text(
                                        'Carrera: ${alumno['carrera']}',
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
                        );
                      },
                    ),
    );
  }
} 