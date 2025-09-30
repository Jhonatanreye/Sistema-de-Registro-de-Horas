import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:math';

class ApiService {
  // URL base del servidor Laravel - ahora sabemos que funciona correctamente
  static const String _baseUrl = 'http://172.16.96.35:8000';
  final http.Client client;

  ApiService({required this.client});

  // Método para Login
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      if (email.isEmpty || password.isEmpty) {
        return _buildErrorResponse('Email y contraseña son requeridos');
      }
      
      // Intentar con la ruta principal de autenticación
      final String loginUrl = '$_baseUrl/api/login';
      print('Intentando login con URL: $loginUrl');
      
      final response = await client
          .post(
            Uri.parse(loginUrl),
            headers: _buildHeaders(),
            body: _encodeRequestBody({
              'email': email.trim(),
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 30));
      
      // Depurar la respuesta
      print('Código de estado: ${response.statusCode}');
      print('Cuerpo de respuesta: ${response.body}');
      
      // Mejor manejo de JSON inválido
      try {
        final responseData = jsonDecode(response.body);
        print('JSON decodificado exitosamente: $responseData');
        return _handleLoginResponse(response, email);
      } catch (jsonError) {
        print('Error al decodificar JSON: $jsonError');
        print('Respuesta recibida: ${response.body}');
        return _buildErrorResponse('Error al procesar la respuesta: ${response.body.substring(0, min(100, response.body.length))}...');
      }
    } on http.ClientException catch (e) {
      print('Error de conexión HTTP: $e');
      return _buildErrorResponse('Error de conexión: ${e.message}');
    } on FormatException catch (e) {
      print('Error de formato: $e');
      return _buildErrorResponse('Error al procesar la respuesta del servidor');
    } catch (e) {
      print('Error inesperado: $e');
      return _buildErrorResponse('Error inesperado: ${e.toString()}');
    }
  }

  // Método para Registrarse
  Future<Map<String, dynamic>> register({
    required String name,
    required String apellidoPaterno,
    required String apellidoMaterno,
    required String matricula,
    required String carrera,
    required String email,
    required String password,
  }) async {
    try {
      final validationError =
          _validateRegistrationFields(name, apellidoPaterno, email, password);
      if (validationError != null) return validationError;

      final response = await client
          .post(
            Uri.parse('$_baseUrl/api/users'),
            headers: _buildHeaders(),
            body: _encodeRequestBody({
              'name': name.trim(),
              'apellido_paterno': apellidoPaterno.trim(),
              'apellido_materno': apellidoMaterno.trim(),
              'matricula': matricula.trim(),
              'carrera': carrera.trim(),
              'email': email.trim(),
              'password': password,
              'password_confirmation': password,
            }),
          )
          .timeout(const Duration(seconds: 30));

      return _handleRegisterResponse(response, name, email);
    } on http.ClientException catch (e) {
      return _buildErrorResponse('Error de conexión: ${e.message}');
    } on FormatException catch (_) {
      return _buildErrorResponse('Error al procesar la respuesta del servidor');
    } catch (e) {
      return _buildErrorResponse('Error inesperado: ${e.toString()}');
    }
  }

  // Método para obtener planes de trabajo del alumno
  Future<Map<String, dynamic>> obtenerPlanesAlumno(
    String alumnoId,
    String token,
  ) async {
    try {
      final response = await client
          .get(
            Uri.parse('$_baseUrl/api/alumnos/$alumnoId/planes'),
            headers: _buildHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return {
          'success': true,
          'data': responseData['data'],
        };
      } else if (response.statusCode == 404) {
        return _buildErrorResponse(
            'No se encontraron planes de trabajo para este alumno');
      } else if (response.statusCode == 401) {
        return _buildErrorResponse('No autorizado - token inválido o expirado');
      } else {
        final errorData = jsonDecode(response.body);
        return _buildErrorResponse(
          errorData['message'] ?? 'Error al obtener los planes de trabajo',
          statusCode: response.statusCode,
        );
      }
    } on http.ClientException catch (e) {
      print('Error de cliente HTTP: ${e.message}');
      return _buildErrorResponse('Error de conexión: ${e.message}');
    } catch (e) {
      print('Error inesperado: $e');
      return _buildErrorResponse('Error inesperado: ${e.toString()}');
    }
  }

  // Método para obtener planes de trabajo del alumno con información del departamento
  Future<Map<String, dynamic>> obtenerPlanesAlumnoConDepartamento(
    String alumnoId,
    String token,
  ) async {
    try {
      print('Obteniendo planes para alumno ID: $alumnoId');
      final response = await client
          .get(
            Uri.parse('$_baseUrl/api/alumnos/$alumnoId/planes'),
            headers: _buildHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      print('Respuesta planes: ${response.statusCode}');
      print('Cuerpo respuesta: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return {
          'success': true,
          'data': responseData['data'] ?? [],
        };
      } else if (response.statusCode == 404) {
        return _buildErrorResponse(
            'No se encontraron planes de trabajo para este alumno');
      } else if (response.statusCode == 401) {
        return _buildErrorResponse('No autorizado - token inválido o expirado');
      } else {
        final errorData = jsonDecode(response.body);
        return _buildErrorResponse(
          errorData['message'] ?? 'Error al obtener los planes de trabajo',
          statusCode: response.statusCode,
        );
      }
    } on http.ClientException catch (e) {
      print('Error de cliente HTTP: ${e.message}');
      return _buildErrorResponse('Error de conexión: ${e.message}');
    } catch (e) {
      print('Error inesperado: $e');
      return _buildErrorResponse('Error inesperado: ${e.toString()}');
    }
  }

  // Método para Registro horas (versión mejorada)
  Future<Map<String, dynamic>> registrarHoras({
    required String alumnoId,
    required String planTrabajoId,
    required double horas,
    required DateTime fecha,
    String descripcion = '', // Descripción opcional con valor por defecto vacío
    required String token,
  }) async {
    try {
      // Validación mejorada
      if (alumnoId.isEmpty)
        return _buildErrorResponse('ID de alumno no proporcionado');
      if (planTrabajoId.isEmpty)
        return _buildErrorResponse('Seleccione un plan de trabajo');
      if (horas <= 0)
        return _buildErrorResponse('Las horas deben ser mayores a 0');
      if (fecha.isAfter(DateTime.now())) {
        return _buildErrorResponse('La fecha no puede ser futura');
      }

      final response = await client
          .post(
            Uri.parse('$_baseUrl/api/alumnos/$alumnoId/horas-trabajadas'),
            headers: _buildHeaders(token),
            body: _encodeRequestBody({
              'plan_trabajo_id': planTrabajoId,
              'horas': horas,
              'fecha': fecha.toIso8601String(),
              'descripcion': descripcion,
            }),
          )
          .timeout(const Duration(seconds: 30));

      return _handleRegistroHorasResponse(response);
    } on http.ClientException catch (e) {
      return _buildErrorResponse('Error de conexión: ${e.message}');
    } on FormatException catch (_) {
      return _buildErrorResponse('Error al procesar la respuesta del servidor');
    } catch (e) {
      return _buildErrorResponse('Error inesperado: ${e.toString()}');
    }
  }

  // Método para obtener horas trabajadas por mes
  Future<Map<String, dynamic>> obtenerHorasPorMes(
    String alumnoId,
    String token,
  ) async {
    try {
      print('Obteniendo horas por mes para alumno ID: $alumnoId');
      final response = await client
          .get(
            Uri.parse('$_baseUrl/api/alumnos/$alumnoId/horas-por-mes'),
            headers: _buildHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      print('Respuesta horas por mes: ${response.statusCode}');
      print('Cuerpo respuesta: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return {
          'success': true,
          'data': responseData['data'] ?? [],
        };
      } else if (response.statusCode == 404) {
        return _buildErrorResponse('No se encontraron registros de horas');
      } else if (response.statusCode == 401) {
        return _buildErrorResponse('No autorizado - token inválido o expirado');
      } else {
        final errorData = jsonDecode(response.body);
        return _buildErrorResponse(
          errorData['message'] ?? 'Error al obtener los registros por mes',
          statusCode: response.statusCode,
        );
      }
    } on http.ClientException catch (e) {
      print('Error de cliente HTTP: ${e.message}');
      return _buildErrorResponse('Error de conexión: ${e.message}');
    } catch (e) {
      print('Error inesperado: $e');
      return _buildErrorResponse('Error inesperado: ${e.toString()}');
    }
  }

  // Método para obtener información de un departamento
  Future<Map<String, dynamic>> obtenerDepartamento(
    String departamentoId,
    String token,
  ) async {
    try {
      print('Obteniendo departamento ID: $departamentoId');
      print('Token usado: ${token.substring(0, 10)}...');
      
      final response = await client
          .get(
            Uri.parse('$_baseUrl/api/departamentos/$departamentoId'),
            headers: _buildHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      print('Respuesta departamento: ${response.statusCode}');
      print('Cuerpo respuesta: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        print('Datos del departamento: ${responseData}');
        
        // Verificar si la respuesta tiene la estructura esperada
        if (responseData['data'] != null) {
          return {
            'success': true,
            'data': responseData['data'],
          };
        } else if (responseData['nombre'] != null) {
          // Si los datos están en la raíz de la respuesta
          return {
            'success': true,
            'data': responseData,
          };
        } else {
          return _buildErrorResponse('La respuesta no contiene datos válidos del departamento');
        }
      } else if (response.statusCode == 404) {
        return _buildErrorResponse('No se encontró el departamento');
      } else if (response.statusCode == 401) {
        return _buildErrorResponse('No autorizado - token inválido o expirado');
      } else {
        final errorData = jsonDecode(response.body);
        return _buildErrorResponse(
          errorData['message'] ?? 'Error al obtener el departamento',
          statusCode: response.statusCode,
        );
      }
    } on http.ClientException catch (e) {
      print('Error de cliente HTTP: ${e.message}');
      return _buildErrorResponse('Error de conexión: ${e.message}');
    } catch (e) {
      print('Error inesperado: $e');
      return _buildErrorResponse('Error inesperado: ${e.toString()}');
    }
  }

  // Método para obtener todos los departamentos
  Future<Map<String, dynamic>> obtenerDepartamentos(String token) async {
    try {
      print('Obteniendo lista de departamentos');
      final response = await client
          .get(
            Uri.parse('$_baseUrl/api/departamentos'),
            headers: _buildHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      print('Respuesta departamentos: ${response.statusCode}');
      print('Cuerpo respuesta: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        // Verificar si la respuesta es un array directo
        if (responseData is List) {
          return {
            'success': true,
            'data': responseData,
          };
        } else if (responseData['data'] != null) {
          return {
            'success': true,
            'data': responseData['data'] ?? [],
          };
        } else {
          return _buildErrorResponse('La respuesta no contiene datos válidos');
        }
      } else if (response.statusCode == 401) {
        return _buildErrorResponse('No autorizado - token inválido o expirado');
      } else {
        final errorData = jsonDecode(response.body);
        return _buildErrorResponse(
          errorData['message'] ?? 'Error al obtener los departamentos',
          statusCode: response.statusCode,
        );
      }
    } on http.ClientException catch (e) {
      print('Error de cliente HTTP: ${e.message}');
      return _buildErrorResponse('Error de conexión: ${e.message}');
    } catch (e) {
      print('Error inesperado: $e');
      return _buildErrorResponse('Error inesperado: ${e.toString()}');
    }
  }

  // Método para obtener todas las áreas
  Future<Map<String, dynamic>> obtenerAreas(String token) async {
    try {
      print('Obteniendo lista de áreas');
      final response = await client
          .get(
            Uri.parse('$_baseUrl/api/areas'),
            headers: _buildHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      print('Respuesta áreas: ${response.statusCode}');
      print('Cuerpo respuesta: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        // Verificar si la respuesta es un array directo
        if (responseData is List) {
          return {
            'success': true,
            'data': responseData,
          };
        } else if (responseData['data'] != null) {
          return {
            'success': true,
            'data': responseData['data'] ?? [],
          };
        } else {
          return _buildErrorResponse('La respuesta no contiene datos válidos');
        }
      } else if (response.statusCode == 401) {
        return _buildErrorResponse('No autorizado - token inválido o expirado');
      } else {
        final errorData = jsonDecode(response.body);
        return _buildErrorResponse(
          errorData['message'] ?? 'Error al obtener las áreas',
          statusCode: response.statusCode,
        );
      }
    } on http.ClientException catch (e) {
      print('Error de cliente HTTP: ${e.message}');
      return _buildErrorResponse('Error de conexión: ${e.message}');
    } catch (e) {
      print('Error inesperado: $e');
      return _buildErrorResponse('Error inesperado: ${e.toString()}');
    }
  }

  // Método para obtener todos los alumnos
  Future<Map<String, dynamic>> obtenerAlumnos(String token) async {
    try {
      print('Obteniendo lista de alumnos');
      final response = await client
          .get(
            Uri.parse('$_baseUrl/api/alumnos'),
            headers: _buildHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      print('Respuesta alumnos: ${response.statusCode}');
      print('Cuerpo respuesta: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        // Verificar si la respuesta es un array directo
        if (responseData is List) {
          return {
            'success': true,
            'data': responseData,
          };
        } else if (responseData['data'] != null) {
          return {
            'success': true,
            'data': responseData['data'] ?? [],
          };
        } else {
          return _buildErrorResponse('La respuesta no contiene datos válidos');
        }
      } else if (response.statusCode == 401) {
        return _buildErrorResponse('No autorizado - token inválido o expirado');
      } else {
        final errorData = jsonDecode(response.body);
        return _buildErrorResponse(
          errorData['message'] ?? 'Error al obtener los alumnos',
          statusCode: response.statusCode,
        );
      }
    } on http.ClientException catch (e) {
      print('Error de cliente HTTP: ${e.message}');
      return _buildErrorResponse('Error de conexión: ${e.message}');
    } catch (e) {
      print('Error inesperado: $e');
      return _buildErrorResponse('Error inesperado: ${e.toString()}');
    }
  }

  // Método para crear un alumno
  Future<Map<String, dynamic>> crearAlumno({
    required String token,
    required String nombre,
    required String apellidoPaterno,
    required String apellidoMaterno,
    required String matricula,
    required String carrera,
    required String email,
    required String password,
  }) async {
    try {
      final response = await client.post(
        Uri.parse('$_baseUrl/api/users'),
        headers: _buildHeaders(token),
        body: jsonEncode({
          'name': nombre,
          'apellido_paterno': apellidoPaterno,
          'apellido_materno': apellidoMaterno,
          'matricula': matricula,
          'carrera': carrera,
          'email': email,
          'password': password,
          'password_confirmation': password,
          'role': 'alumno', // Especificamos que es un alumno
        }),
      );

      if (response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        return {
          'success': true,
          'data': responseData['data'] ?? responseData,
          'message': 'Alumno y cuenta de usuario creados exitosamente',
        };
      } else {
        final errorData = jsonDecode(response.body);
        return _buildErrorResponse(
          errorData['message'] ?? 'Error al crear el alumno y su cuenta de usuario',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return _buildErrorResponse('Error: ${e.toString()}');
    }
  }

  // Método para actualizar un alumno
  Future<Map<String, dynamic>> actualizarAlumno({
    required String token,
    required String id,
    required String nombre,
    required String apellidoPaterno,
    required String apellidoMaterno,
    required String matricula,
    required String carrera,
    required String email,
  }) async {
    try {
      final response = await client.put(
        Uri.parse('$_baseUrl/api/alumnos/$id'),
        headers: _buildHeaders(token),
        body: jsonEncode({
          'nombre': nombre,
          'apellido_paterno': apellidoPaterno,
          'apellido_materno': apellidoMaterno,
          'matricula': matricula,
          'carrera': carrera,
          'email': email,
        }),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return {
          'success': true,
          'data': responseData['data'] ?? responseData,
        };
      } else {
        final errorData = jsonDecode(response.body);
        return _buildErrorResponse(
          errorData['message'] ?? 'Error al actualizar el alumno',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return _buildErrorResponse('Error: ${e.toString()}');
    }
  }

  // Método para eliminar un alumno
  Future<Map<String, dynamic>> eliminarAlumno(String token, String id) async {
    http.Response? response;
    try {
      response = await client.delete(
        Uri.parse('$_baseUrl/api/alumnos/$id'),
        headers: _buildHeaders(token),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        // Si la respuesta está vacía o es 204 (No Content), consideramos que fue exitoso
        return {
          'success': true,
          'message': 'Alumno eliminado exitosamente',
        };
      } else {
        // Solo intentamos decodificar el JSON si hay contenido en la respuesta
        if (response.body.isNotEmpty) {
          final errorData = jsonDecode(response.body);
          return _buildErrorResponse(
            errorData['message'] ?? 'Error al eliminar el alumno',
            statusCode: response.statusCode,
          );
        } else {
          return _buildErrorResponse(
            'Error al eliminar el alumno',
            statusCode: response.statusCode,
          );
        }
      }
    } catch (e) {
      // Si hay un error de formato JSON, pero el status code fue 200/204, consideramos que fue exitoso
      if (e is FormatException && (response?.statusCode == 200 || response?.statusCode == 204)) {
        return {
          'success': true,
          'message': 'Alumno eliminado exitosamente',
        };
      }
      return _buildErrorResponse('Error: ${e.toString()}');
    }
  }

  // Método para eliminar un plan de trabajo (versión admin)
  Future<Map<String, dynamic>> eliminarPlanTrabajoAdmin(String token, String id) async {
    http.Response? response;
    try {
      response = await client.delete(
        Uri.parse('$_baseUrl/api/planes-trabajo/$id'),
        headers: _buildHeaders(token),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        return {
          'success': true,
          'message': 'Plan de trabajo eliminado exitosamente',
        };
      } else {
        if (response.body.isNotEmpty) {
          final errorData = jsonDecode(response.body);
          return _buildErrorResponse(
            errorData['message'] ?? 'Error al eliminar el plan de trabajo',
            statusCode: response.statusCode,
          );
        } else {
          return _buildErrorResponse(
            'Error al eliminar el plan de trabajo',
            statusCode: response.statusCode,
          );
        }
      }
    } catch (e) {
      if (e is FormatException && (response?.statusCode == 200 || response?.statusCode == 204)) {
        return {
          'success': true,
          'message': 'Plan de trabajo eliminado exitosamente',
        };
      }
      return _buildErrorResponse('Error: ${e.toString()}');
    }
  }

  // Método para asignar un alumno a un departamento, área y plan de trabajo
  Future<Map<String, dynamic>> asignarAlumno(
    String token,
    int alumnoId,
    String departamentoId,
    String areaId,
    String planTrabajo,
    String fechaInicio,
    String fechaFin,
  ) async {
    try {
      print('Asignando alumno: $alumnoId');
      print('Departamento: $departamentoId');
      print('Área: $areaId');
      print('Plan de trabajo: $planTrabajo');
      print('Fecha inicio: $fechaInicio');
      print('Fecha fin: $fechaFin');
      
      // Asignar departamento
      final responseDepartamento = await client.post(
        Uri.parse('$_baseUrl/api/departamentos/$departamentoId/asignar-alumno'),
        headers: _buildHeaders(token),
        body: jsonEncode({
          'alumno_id': alumnoId,
        }),
      );

      print('Respuesta asignación departamento: ${responseDepartamento.statusCode}');
      print('Cuerpo respuesta departamento: ${responseDepartamento.body}');

      if (responseDepartamento.statusCode != 200) {
        final error = jsonDecode(responseDepartamento.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Error al asignar departamento',
        };
      }

      // Asignar área
      final responseArea = await client.post(
        Uri.parse('$_baseUrl/api/alumnos/$alumnoId/asignar-area'),
        headers: _buildHeaders(token),
        body: jsonEncode({
          'area_id': areaId,
        }),
      );

      print('Respuesta asignación área: ${responseArea.statusCode}');
      print('Cuerpo respuesta área: ${responseArea.body}');

      if (responseArea.statusCode != 200) {
        final error = jsonDecode(responseArea.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Error al asignar área',
        };
      }

      // Solo asignar plan de trabajo si se proporciona uno
      if (planTrabajo.isNotEmpty) {
        try {
          final responsePlan = await client.post(
            Uri.parse('$_baseUrl/api/planes-trabajo/$planTrabajo/asignar-alumno'),
            headers: _buildHeaders(token),
            body: jsonEncode({
              'alumno_id': alumnoId,
              'fecha_inicio': fechaInicio,
              'fecha_fin': fechaFin,
            }),
          );

          print('Respuesta asignación plan: ${responsePlan.statusCode}');
          print('Cuerpo respuesta plan: ${responsePlan.body}');

          if (responsePlan.statusCode != 200) {
            // Si falla la asignación del plan, no lo consideramos un error fatal
            print('Advertencia: No se pudo asignar el plan de trabajo');
          }
        } catch (e) {
          // Si hay un error al asignar el plan, lo ignoramos ya que no es crítico
          print('Advertencia: Error al asignar plan de trabajo: $e');
        }
      }

      return {
        'success': true,
        'message': 'Departamento y área asignados correctamente',
      };
    } catch (e) {
      print('Error en asignarAlumno: $e');
      return {
        'success': false,
        'message': 'Error de conexión: ${e.toString()}',
      };
    }
  }

  // Método para obtener todos los planes de trabajo
  Future<Map<String, dynamic>> obtenerPlanesTrabajo(String token) async {
    try {
      print('Obteniendo lista de planes de trabajo');
      final response = await client
          .get(
            Uri.parse('$_baseUrl/api/planes-trabajo'),
            headers: _buildHeaders(token),
          )
          .timeout(const Duration(seconds: 30));

      print('Respuesta planes de trabajo: ${response.statusCode}');
      print('Cuerpo respuesta: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        // Verificar si la respuesta es un array directo
        if (responseData is List) {
          return {
            'success': true,
            'data': responseData,
          };
        } else if (responseData['data'] != null) {
          return {
            'success': true,
            'data': responseData['data'] ?? [],
          };
        } else {
          return _buildErrorResponse('La respuesta no contiene datos válidos');
        }
      } else if (response.statusCode == 401) {
        return _buildErrorResponse('No autorizado - token inválido o expirado');
      } else {
        final errorData = jsonDecode(response.body);
        return _buildErrorResponse(
          errorData['message'] ?? 'Error al obtener los planes de trabajo',
          statusCode: response.statusCode,
        );
      }
    } on http.ClientException catch (e) {
      print('Error de cliente HTTP: ${e.message}');
      return _buildErrorResponse('Error de conexión: ${e.message}');
    } catch (e) {
      print('Error inesperado: $e');
      return _buildErrorResponse('Error inesperado: ${e.toString()}');
    }
  }

  // Método para crear un departamento
  Future<Map<String, dynamic>> crearDepartamento(String token, String nombre) async {
    try {
      final response = await client.post(
        Uri.parse('$_baseUrl/api/departamentos'),
        headers: _buildHeaders(token),
        body: jsonEncode({
          'nombre': nombre,
        }),
      );

      if (response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        return {
          'success': true,
          'data': responseData['data'] ?? responseData,
        };
      } else {
        final errorData = jsonDecode(response.body);
        return _buildErrorResponse(
          errorData['message'] ?? 'Error al crear el departamento',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return _buildErrorResponse('Error: ${e.toString()}');
    }
  }

  // Método para actualizar un departamento
  Future<Map<String, dynamic>> actualizarDepartamento(
    String token,
    String id,
    String nombre,
  ) async {
    try {
      final response = await client.put(
        Uri.parse('$_baseUrl/api/departamentos/$id'),
        headers: _buildHeaders(token),
        body: jsonEncode({
          'nombre': nombre,
        }),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return {
          'success': true,
          'data': responseData['data'] ?? responseData,
        };
      } else {
        final errorData = jsonDecode(response.body);
        return _buildErrorResponse(
          errorData['message'] ?? 'Error al actualizar el departamento',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return _buildErrorResponse('Error: ${e.toString()}');
    }
  }

  // Método para eliminar un departamento
  Future<Map<String, dynamic>> eliminarDepartamento(String token, String id) async {
    http.Response? response;
    try {
      response = await client.delete(
        Uri.parse('$_baseUrl/api/departamentos/$id'),
        headers: _buildHeaders(token),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        // Si la respuesta está vacía o es 204 (No Content), consideramos que fue exitoso
        return {
          'success': true,
          'message': 'Departamento eliminado exitosamente',
        };
      } else {
        // Solo intentamos decodificar el JSON si hay contenido en la respuesta
        if (response.body.isNotEmpty) {
          final errorData = jsonDecode(response.body);
          return _buildErrorResponse(
            errorData['message'] ?? 'Error al eliminar el departamento',
            statusCode: response.statusCode,
          );
        } else {
          return _buildErrorResponse(
            'Error al eliminar el departamento',
            statusCode: response.statusCode,
          );
        }
      }
    } catch (e) {
      // Si hay un error de formato JSON, pero el status code fue 200/204, consideramos que fue exitoso
      if (e is FormatException && (response?.statusCode == 200 || response?.statusCode == 204)) {
        return {
          'success': true,
          'message': 'Departamento eliminado exitosamente',
        };
      }
      return _buildErrorResponse('Error: ${e.toString()}');
    }
  }

  // Método para crear un área
  Future<Map<String, dynamic>> crearArea(String token, String nombre, String departamentoId) async {
    try {
      final response = await client.post(
        Uri.parse('$_baseUrl/api/areas'),
        headers: _buildHeaders(token),
        body: jsonEncode({
          'nombre': nombre,
          'departamento_id': departamentoId,
        }),
      );

      if (response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        return {
          'success': true,
          'data': responseData['data'] ?? responseData,
        };
      } else {
        final errorData = jsonDecode(response.body);
        return _buildErrorResponse(
          errorData['message'] ?? 'Error al crear el área',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return _buildErrorResponse('Error: ${e.toString()}');
    }
  }

  // Método para actualizar un área
  Future<Map<String, dynamic>> actualizarArea(
    String token,
    String id,
    String nombre,
    String departamentoId,
  ) async {
    try {
      final response = await client.put(
        Uri.parse('$_baseUrl/api/areas/$id'),
        headers: _buildHeaders(token),
        body: jsonEncode({
          'nombre': nombre,
          'departamento_id': departamentoId,
        }),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return {
          'success': true,
          'data': responseData['data'] ?? responseData,
        };
      } else {
        final errorData = jsonDecode(response.body);
        return _buildErrorResponse(
          errorData['message'] ?? 'Error al actualizar el área',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return _buildErrorResponse('Error: ${e.toString()}');
    }
  }

  // Método para eliminar un área
  Future<Map<String, dynamic>> eliminarArea(String token, String id) async {
    http.Response? response;
    try {
      response = await client.delete(
        Uri.parse('$_baseUrl/api/areas/$id'),
        headers: _buildHeaders(token),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        // Si la respuesta está vacía o es 204 (No Content), consideramos que fue exitoso
        return {
          'success': true,
          'message': 'Área eliminada exitosamente',
        };
      } else {
        // Solo intentamos decodificar el JSON si hay contenido en la respuesta
        if (response.body.isNotEmpty) {
          final errorData = jsonDecode(response.body);
          return _buildErrorResponse(
            errorData['message'] ?? 'Error al eliminar el área',
            statusCode: response.statusCode,
          );
        } else {
          return _buildErrorResponse(
            'Error al eliminar el área',
            statusCode: response.statusCode,
          );
        }
      }
    } catch (e) {
      // Si hay un error de formato JSON, pero el status code fue 200/204, consideramos que fue exitoso
      if (e is FormatException && (response?.statusCode == 200 || response?.statusCode == 204)) {
        return {
          'success': true,
          'message': 'Área eliminada exitosamente',
        };
      }
      return _buildErrorResponse('Error: ${e.toString()}');
    }
  }

  // Método para crear un plan de trabajo
  Future<Map<String, dynamic>> crearPlanTrabajo(
    String token,
    String nombre,
    int horasRequeridas,
    String descripcion,
  ) async {
    try {
      final response = await client.post(
        Uri.parse('$_baseUrl/api/planes-trabajo'),
        headers: _buildHeaders(token),
        body: jsonEncode({
          'nombre': nombre,
          'horas_requeridas': horasRequeridas,
          'descripcion': descripcion,
        }),
      );

      if (response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        return {
          'success': true,
          'data': responseData['data'] ?? responseData,
        };
      } else {
        final errorData = jsonDecode(response.body);
        return _buildErrorResponse(
          errorData['message'] ?? 'Error al crear el plan de trabajo',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return _buildErrorResponse('Error: ${e.toString()}');
    }
  }

  // Método para actualizar un plan de trabajo
  Future<Map<String, dynamic>> actualizarPlanTrabajo(
    String token,
    String id,
    String nombre,
    int horasRequeridas,
    String descripcion,
  ) async {
    try {
      final response = await client.put(
        Uri.parse('$_baseUrl/api/planes-trabajo/$id'),
        headers: _buildHeaders(token),
        body: jsonEncode({
          'nombre': nombre,
          'horas_requeridas': horasRequeridas,
          'descripcion': descripcion,
        }),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return {
          'success': true,
          'data': responseData['data'] ?? responseData,
        };
      } else {
        final errorData = jsonDecode(response.body);
        return _buildErrorResponse(
          errorData['message'] ?? 'Error al actualizar el plan de trabajo',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return _buildErrorResponse('Error: ${e.toString()}');
    }
  }

  // Método para eliminar un plan de trabajo
  Future<Map<String, dynamic>> eliminarPlanTrabajo(String token, String id) async {
    http.Response? response;
    try {
      response = await client.delete(
        Uri.parse('$_baseUrl/api/planes-trabajo/$id'),
        headers: _buildHeaders(token),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        return {
          'success': true,
          'message': 'Plan de trabajo eliminado exitosamente',
        };
      } else {
        if (response.body.isNotEmpty) {
          final errorData = jsonDecode(response.body);
          return _buildErrorResponse(
            errorData['message'] ?? 'Error al eliminar el plan de trabajo',
            statusCode: response.statusCode,
          );
        } else {
          return _buildErrorResponse(
            'Error al eliminar el plan de trabajo',
            statusCode: response.statusCode,
          );
        }
      }
    } catch (e) {
      if (e is FormatException && (response?.statusCode == 200 || response?.statusCode == 204)) {
        return {
          'success': true,
          'message': 'Plan de trabajo eliminado exitosamente',
        };
      }
      return _buildErrorResponse('Error: ${e.toString()}');
    }
  }

  // Método para actualizar fechas de un plan de trabajo
  Future<Map<String, dynamic>> actualizarFechasPlan(
    String token,
    String planId,
    String alumnoId,
    String fechaInicio,
    String fechaFin,
  ) async {
    try {
      final response = await client.put(
        Uri.parse('$_baseUrl/api/planes-trabajo/$planId/actualizar-fechas/$alumnoId'),
        headers: _buildHeaders(token),
        body: jsonEncode({
          'fecha_inicio': fechaInicio,
          'fecha_fin': fechaFin,
        }),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return {
          'success': true,
          'message': 'Fechas actualizadas exitosamente',
          'data': responseData['data'],
        };
      } else {
        final errorData = jsonDecode(response.body);
        return _buildErrorResponse(
          errorData['message'] ?? 'Error al actualizar las fechas',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return _buildErrorResponse('Error: ${e.toString()}');
    }
  }

  // Método para desasignar un plan de trabajo de un alumno
  Future<Map<String, dynamic>> desasignarPlanTrabajo(
    String token,
    String planId,
    String alumnoId,
  ) async {
    try {
      print('Desasignando plan $planId del alumno $alumnoId');
      final response = await client.delete(
        Uri.parse('$_baseUrl/api/alumnos/$alumnoId/planes/$planId'),
        headers: _buildHeaders(token),
      );

      print('Respuesta desasignación: ${response.statusCode}');
      print('Cuerpo respuesta: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        return {
          'success': true,
          'message': 'Plan desasignado exitosamente',
        };
      } else {
        final errorData = jsonDecode(response.body);
        return _buildErrorResponse(
          errorData['message'] ?? 'Error al desasignar el plan de trabajo',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      print('Error en desasignarPlanTrabajo: $e');
      return _buildErrorResponse('Error: ${e.toString()}');
    }
  }

  // --- Métodos auxiliares ---

  Map<String, String> _buildHeaders([String? token]) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  String _encodeRequestBody(Map<String, dynamic> data) => json.encode(data);

  Map<String, dynamic> _buildErrorResponse(
    String message, {
    int? statusCode,
    Map<String, dynamic>? errors,
    dynamic data,
  }) {
    return {
      'success': false,
      'message': message,
      if (statusCode != null) 'statusCode': statusCode,
      if (errors != null) 'errors': errors,
      if (data != null) 'data': data,
    };
  }

  Map<String, dynamic>? _validateRegistrationFields(
      String name, String apellidoPaterno, String email, String password) {
    if (name.isEmpty ||
        apellidoPaterno.isEmpty ||
        email.isEmpty ||
        password.isEmpty) {
      return _buildErrorResponse(
          'Nombre, apellidos, email y contraseña son requeridos');
    }
    if (password.length < 8) {
      return _buildErrorResponse(
          'La contraseña debe tener al menos 8 caracteres');
    }
    return null;
  }

  Map<String, dynamic> _handleLoginResponse(
      http.Response response, String email) {
    if (response.statusCode != 200) {
      final errorData = jsonDecode(response.body);
      return _buildErrorResponse(
        errorData['message'] ?? _getErrorMessage(response.statusCode),
        statusCode: response.statusCode,
      );
    }

    final responseData = jsonDecode(response.body);
    print('Respuesta del servidor: $responseData'); // Depuración

    if (responseData['user'] == null) {
      print('ADVERTENCIA: Datos de usuario no encontrados en la respuesta');
      return _buildErrorResponse('Datos de usuario no recibidos');
    }

    // Verificar que el token esté presente
    if (responseData['token'] == null) {
      print('ADVERTENCIA: Token no encontrado en la respuesta');
      return _buildErrorResponse('Token no recibido');
    }

    // Construir los datos del usuario
    final userData = _buildUserData(responseData, email);
    print('Datos de usuario procesados: $userData'); // Depuración

    return <String, dynamic>{
      'success': true,
      'user': userData,
      'token': userData['token'],
      'alumno': responseData['alumno'] ?? <String, dynamic>{},
    };
  }

  Map<String, dynamic> _handleRegisterResponse(
      http.Response response, String name, String email) {
    if (response.statusCode != 201) {
      final errorData = jsonDecode(response.body);
      return _buildErrorResponse(
        errorData['message'] ?? _getErrorMessage(response.statusCode),
        statusCode: response.statusCode,
        errors: errorData['errors'] ?? {},
      );
    }

    final responseData = jsonDecode(response.body);
    if (responseData['token'] != null) {
      final userData = _buildUserData(responseData, email, defaultName: name);
      return {
        'success': true,
        'user': userData,
        'token': userData['token'],
      };
    }

    return {
      'success': true,
      'message': 'Registro exitoso. Por favor inicia sesión.',
    };
  }

  Map<String, dynamic> _handleRegistroHorasResponse(http.Response response) {
    if (response.statusCode == 201) {
      final responseData = json.decode(response.body);
      return {
        'success': true,
        'message': 'Horas registradas exitosamente',
        'data': responseData,
      };
    } else if (response.statusCode == 401) {
      return _buildErrorResponse('No autorizado - token inválido o expirado');
    } else if (response.statusCode == 409) {
      final errorData = json.decode(response.body);
      return _buildErrorResponse(
        errorData['message'] ??
            'Ya existe un registro para este alumno en la fecha especificada',
        statusCode: response.statusCode,
      );
    } else if (response.statusCode == 422) {
      final errors = json.decode(response.body)['errors'];
      return _buildErrorResponse(
        'Error de validación: ${errors.values.first.first}',
        errors: errors,
      );
    } else {
      final errorData = json.decode(response.body);
      return _buildErrorResponse(
        errorData['message'] ?? 'Error del servidor: ${response.statusCode}',
        statusCode: response.statusCode,
      );
    }
  }

  Map<String, dynamic> _buildUserData(
      Map<String, dynamic> responseData, String email,
      {String? defaultName}) {
    // Verificar la estructura de la respuesta
    print('Estructura de respuesta en _buildUserData: $responseData');

    try {
      // Extraer datos con manejo de errores
      final user = responseData['user'] as Map<String, dynamic>? ?? {};
      final alumno = responseData['alumno'] as Map<String, dynamic>? ?? {};
      final userId = user['id']?.toString() ?? '0';
      final userName = user['name']?.toString() ?? defaultName ?? email.split('@').first;
      final userEmail = user['email']?.toString() ?? email;
      final token = responseData['token']?.toString();
      final role = user['role']?.toString() ?? 'user';

      // Verificar datos críticos
      if (userId == '0') {
        print('ERROR: ID de usuario no encontrado en la respuesta');
      }
      if (token == null) {
        print('ERROR: Token no encontrado en la respuesta');
      }

      // Construir el mapa de retorno con tipos explícitos
      return <String, dynamic>{
        'id': userId,
        'name': userName,
        'email': userEmail,
        'token': token,
        'role': role,
        'alumno': alumno,
      };
    } catch (e) {
      print('Error al procesar datos del usuario: $e');
      return <String, dynamic>{
        'id': '0',
        'name': defaultName ?? email.split('@').first,
        'email': email,
        'token': null,
        'role': 'user',
        'alumno': <String, dynamic>{},
      };
    }
  }

  String _getErrorMessage(int statusCode) {
    switch (statusCode) {
      case 400:
        return 'Solicitud incorrecta';
      case 401:
        return 'Credenciales inválidas';
      case 403:
        return 'Acceso no autorizado';
      case 404:
        return 'Recurso no encontrado';
      case 422:
        return 'Datos de validación fallidos';
      case 500:
        return 'Error interno del servidor';
      default:
        return 'Error de conexión (Código: $statusCode)';
    }
  }
}
