import 'package:flutter/material.dart';
import 'Inicio.dart';
import 'DrawerMenu.dart';
import '../src/api_login.dart';
import 'package:http/http.dart' as http;
import 'RegistrarHoras.dart';

class WelcomeScreen extends StatefulWidget {
  static const routeName = '/welcome';
  final Map<String, dynamic> userData;

  const WelcomeScreen({
    Key? key,
    required this.userData,
  }) : super(key: key);

  @override
  _WelcomeScreenState createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with AutomaticKeepAliveClientMixin {
  final _apiService = ApiService(client: http.Client());
  List<dynamic> _planesTrabajo = [];
  List<dynamic> _horasPorMes = [];
  bool _isLoading = true;
  bool _isLoadingHoras = true;
  String _errorMessage = '';
  String _errorMessageHoras = '';
  Map<String, dynamic>? _departamento;
  late Map<String, dynamic> _currentUserData;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    print('Datos recibidos en Welcome: ${widget.userData}'); // Debug
    if (widget.userData is Map<String, dynamic>) {
      _currentUserData = Map<String, dynamic>.from(widget.userData);
    } else {
      _currentUserData = {
        'name': widget.userData['name'],
        'email': widget.userData['email'],
        'token': widget.userData['token'],
        'alumno': widget.userData['alumno'],
        'id': widget.userData['id'],
      };
    }
    print('Datos del usuario inicializados: $_currentUserData'); // Debug
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _isLoadingHoras = true;
      _errorMessage = '';
      _errorMessageHoras = '';
    });

    try {
      if (_currentUserData.isEmpty || _currentUserData['token'] == null) {
        setState(() {
          _errorMessage =
              'Sesión no válida. Por favor, inicie sesión nuevamente.';
          _isLoading = false;
          _isLoadingHoras = false;
        });
        return;
      }

      await Future.wait([
        _cargarDepartamento(),
        _cargarPlanesTrabajo(),
        _cargarHorasPorMes(),
      ]);

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _isLoadingHoras = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Error al cargar los datos: ${e.toString()}';
        _isLoading = false;
        _isLoadingHoras = false;
      });
    }
  }

  Future<void> _cargarDepartamento() async {
    if (!mounted) return;

    try {
      final String departamentoId =
          _currentUserData['alumno']?['departamento_id']?.toString() ?? '';
      final String token = _currentUserData['token'] ?? '';

      if (departamentoId.isEmpty || token.isEmpty) {
        return;
      }

      final response = await _apiService.obtenerDepartamento(
        departamentoId,
        token,
      );

      if (mounted) {
        if (response['success']) {
          setState(() {
            _departamento = response['data'];
          });
        }
      }
    } catch (e) {
      print('Error al cargar departamento: $e');
    }
  }

  Future<void> _cargarPlanesTrabajo() async {
    if (!mounted) return;

    try {
      final alumnoId = _currentUserData['alumno']?['id']?.toString();
      final token = _currentUserData['token'];

      if (alumnoId == null || token == null || alumnoId.isEmpty) {
        setState(() {
          _errorMessage = 'Datos de alumno no disponibles';
        });
        return;
      }

      print('Cargando planes para alumno ID: $alumnoId'); // Debug
      final response = await _apiService.obtenerPlanesAlumnoConDepartamento(
        alumnoId,
        token,
      );

      if (!mounted) return;

      if (response['success']) {
        print('Datos de planes recibidos: ${response['data']}');
        setState(() {
          _planesTrabajo = response['data'] ?? [];
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage =
              response['message'] ?? 'Error al cargar planes de trabajo';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Error al cargar planes: ${e.toString()}';
      });
    }
  }

  Future<void> _cargarHorasPorMes() async {
    if (!mounted) return;

    try {
      final alumnoId = _currentUserData['alumno']?['id']?.toString();
      final token = _currentUserData['token'];

      print('Intentando cargar horas para alumno ID: $alumnoId'); // Debug

      if (alumnoId == null || token == null || alumnoId.isEmpty) {
        print('Error: ID de alumno no disponible o vacío'); // Debug
        setState(() {
          _errorMessageHoras = 'Datos de alumno no disponibles';
        });
        return;
      }

      final response = await _apiService.obtenerHorasPorMes(
        alumnoId,
        token,
      );

      if (!mounted) return;

      if (response['success']) {
        print('Datos de horas por mes recibidos: ${response['data']}');
        setState(() {
          _horasPorMes = response['data'] ?? [];
          _errorMessageHoras = '';
        });
      } else {
        setState(() {
          _errorMessageHoras =
              response['message'] ?? 'Error al cargar horas por mes';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessageHoras = 'Error al cargar horas: ${e.toString()}';
      });
    }
  }

  String _getNombreMes(dynamic mes) {
    if (mes == null) return 'Mes desconocido';

    int mesNumero;
    if (mes is String) {
      mesNumero = int.tryParse(mes) ?? 1;
    } else if (mes is int) {
      mesNumero = mes;
    } else {
      return 'Mes desconocido';
    }

    final meses = [
      'Enero',
      'Febrero',
      'Marzo',
      'Abril',
      'Mayo',
      'Junio',
      'Julio',
      'Agosto',
      'Septiembre',
      'Octubre',
      'Noviembre',
      'Diciembre'
    ];

    if (mesNumero < 1 || mesNumero > 12) return 'Mes inválido';
    return meses[mesNumero - 1];
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacementNamed(
          context,
          WelcomeScreen.routeName,
          arguments: _currentUserData,
        );
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Row(
            children: [
              const Icon(Icons.school, color: Color(0xFF2C3E50)),
              const SizedBox(width: 8),
              const Text(
                'Registro de horas',
                style: TextStyle(
                  color: Color(0xFF2C3E50),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: Color(0xFF2C3E50)),
          // actions: [
          //   IconButton(
          //     icon: const Icon(Icons.refresh, color: Color(0xFF2C3E50)),
          //     onPressed: _cargarDatos,
          //   ),
          //   Padding(
          //     padding: const EdgeInsets.all(8.0),
          //     child: CircleAvatar(
          //       backgroundColor: const Color(0xFF2C3E50).withOpacity(0.1),
          //       child: const Icon(Icons.person, color: Color(0xFF2C3E50)),
          //     ),
          //   ),
          // ],
        ),
        drawer: DrawerMenu(
          userName: _currentUserData['name'] ?? 'Usuario',
          userEmail: _currentUserData['email'] ?? '',
          alumnoId: _currentUserData['alumno']?['id']?.toString() ?? '',
          token: _currentUserData['token'] ?? '',
          alumno: _currentUserData['alumno'],
        ),
        body: Container(
          color: const Color(0xFFECF0F1),
          child: SafeArea(
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height -
                      AppBar().preferredSize.height -
                      MediaQuery.of(context).padding.top,
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Bienvenida y avatar
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Bienvenido/a',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2C3E50),
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      const Color(0xFF2C3E50).withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: CircleAvatar(
                              radius: 25,
                              backgroundColor:
                                  const Color(0xFF2C3E50).withOpacity(0.1),
                              child: const Icon(Icons.person,
                                  color: Color(0xFF2C3E50), size: 30),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      if (_errorMessage.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 20.0),
                          child: Text(
                            _errorMessage,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      // Información del usuario
                      Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        color: const Color(0xFF2C3E50),
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _currentUserData['name'] ?? 'Usuario',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 10),
                              // Indicador de estado
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color:
                                      const Color(0xFF3498DB).withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF3498DB),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const Text(
                                      'Activo',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 15),
                              if (_departamento != null) ...[
                                Row(
                                  children: [
                                    const Icon(Icons.business,
                                        color: Color(0xFF3498DB), size: 20),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        _departamento!['nombre'] ??
                                            'Departamento no asignado',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                              ],
                              if (_planesTrabajo.isNotEmpty) ...[
                                Row(
                                  children: [
                                    const Icon(Icons.assignment,
                                        color: Color(0xFF3498DB), size: 20),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        _planesTrabajo[0]['nombre'] ??
                                            'Plan no asignado',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    const Icon(Icons.timer,
                                        color: Color(0xFF3498DB), size: 20),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Horas requeridas: ${_planesTrabajo[0]['horas_requeridas'] ?? '0'}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    const Icon(Icons.check_circle,
                                        color: Color(0xFF3498DB), size: 20),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Horas completadas: ${_planesTrabajo[0]['pivot']?['horas_completadas'] ?? '0'}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 15),
                                // Barra de progreso
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: LinearProgressIndicator(
                                    value: _planesTrabajo.isNotEmpty &&
                                            _planesTrabajo[0]['pivot']
                                                    ?['horas_completadas'] !=
                                                null &&
                                            _planesTrabajo[0]
                                                    ['horas_requeridas'] !=
                                                null
                                        ? (double.parse(_planesTrabajo[0]
                                                        ['pivot']
                                                    ['horas_completadas']
                                                .toString()) /
                                            double.parse(_planesTrabajo[0]
                                                    ['horas_requeridas']
                                                .toString()))
                                        : 0.0,
                                    backgroundColor:
                                        Colors.white.withOpacity(0.2),
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                            Color(0xFF3498DB)),
                                    minHeight: 10,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                // Porcentaje de progreso y tiempo restante
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _planesTrabajo.isNotEmpty &&
                                              _planesTrabajo[0]['pivot']
                                                      ?['horas_completadas'] !=
                                                  null &&
                                              _planesTrabajo[0]
                                                      ['horas_requeridas'] !=
                                                  null
                                          ? '${((double.parse(_planesTrabajo[0]['pivot']['horas_completadas'].toString()) / double.parse(_planesTrabajo[0]['horas_requeridas'].toString())) * 100).toStringAsFixed(1)}% completado'
                                          : '0% completado',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Text(
                                      _planesTrabajo.isNotEmpty &&
                                              _planesTrabajo[0]
                                                      ['horas_requeridas'] !=
                                                  null &&
                                              _planesTrabajo[0]['pivot']
                                                      ?['horas_completadas'] !=
                                                  null
                                          ? '${(double.parse(_planesTrabajo[0]['horas_requeridas'].toString()) - double.parse(_planesTrabajo[0]['pivot']['horas_completadas'].toString())).toStringAsFixed(1)} hrs restantes'
                                          : '0 hrs restantes',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ] else ...[
                                const Text(
                                  'No hay plan de trabajo asignado',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Botón de Registrar Hora
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            final userData = {
                              'name': _currentUserData['name'],
                              'email': _currentUserData['email'],
                              'token': _currentUserData['token'],
                              'alumno': _currentUserData['alumno'],
                              'id': _currentUserData['id'],
                            };

                            Navigator.pushNamed(
                              context,
                              RegistrarHorasScreen.routeName,
                              arguments: {
                                'alumnoId': _currentUserData['id'],
                                'token': _currentUserData['token'],
                                'userName': _currentUserData['name'],
                                'userEmail': _currentUserData['email'],
                                'alumno': _currentUserData['alumno'],
                              },
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF3498DB),
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            'Registrar Hora',
                            style: TextStyle(fontSize: 16, color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Registros por mes
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF2C3E50).withOpacity(0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Registros por mes',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF2C3E50),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF3498DB)
                                        .withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    'Total: ${_horasPorMes.fold<double>(0, (sum, item) => sum + (double.tryParse(item['horas']?.toString() ?? '0') ?? 0)).toStringAsFixed(1)} hrs',
                                    style: const TextStyle(
                                      color: Color(0xFF3498DB),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 15),
                            if (_isLoadingHoras)
                              const Center(
                                  child: CircularProgressIndicator(
                                      color: Color(0xFF2C3E50)))
                            else if (_errorMessageHoras.isNotEmpty)
                              Center(child: Text(_errorMessageHoras))
                            else if (_horasPorMes.isEmpty)
                              Center(
                                child: Column(
                                  children: [
                                    const Icon(
                                      Icons.history,
                                      size: 48,
                                      color: Color(0xFF2C3E50),
                                    ),
                                    const SizedBox(height: 16),
                                    const Text(
                                      'No hay registros disponibles',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Color(0xFF2C3E50),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            else
                              ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: _horasPorMes.length,
                                itemBuilder: (context, index) {
                                  final registro = _horasPorMes[index];
                                  return Card(
                                    margin:
                                        const EdgeInsets.symmetric(vertical: 5),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    color: Colors.white,
                                    child: ListTile(
                                      leading: Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF3498DB)
                                              .withOpacity(0.1),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: const Icon(
                                          Icons.calendar_today,
                                          color: Color(0xFF3498DB),
                                          size: 20,
                                        ),
                                      ),
                                      title: Text(
                                        _getNombreMes(registro['mes']),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w500,
                                          color: Color(0xFF2C3E50),
                                        ),
                                      ),
                                      trailing: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF3498DB),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          '${registro['horas']?.toString() ?? '0'} horas',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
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
        ),
      ),
    );
  }
}
