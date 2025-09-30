import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:login/src/api_login.dart';

class Registrarte extends StatefulWidget {
  static const routeName = '/users';

  const Registrarte({Key? key}) : super(key: key);

  @override
  _RegistrarteState createState() => _RegistrarteState();
}

class _RegistrarteState extends State<Registrarte> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _apellidoPaternoController = TextEditingController();
  final _apellidoMaternoController = TextEditingController();
  final _matriculaController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  String _errorMessage = '';
  String? _selectedCarrera;

  final List<String> _carreras = [
    'Ingeniería en Sistemas',
    'Enfermeria',
    'Contaduria',
    'Teologia',
    'Gastronomia',
    'Entrenamiento Fisico y deportivo',
    'Psicología',
    'Educacion',
    'Diseño Grafico',
    'Nutricion'
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _apellidoPaternoController.dispose();
    _apellidoMaternoController.dispose();
    _matriculaController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (_passwordController.text != _confirmPasswordController.text) {
      setState(() => _errorMessage = 'Las contraseñas no coinciden');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    final apiService = ApiService(client: http.Client());
    final result = await apiService.register(
      name: _nameController.text,
      apellidoPaterno: _apellidoPaternoController.text,
      apellidoMaterno: _apellidoMaternoController.text,
      matricula: _matriculaController.text,
      carrera: _selectedCarrera ?? '',
      email: _emailController.text,
      password: _passwordController.text,
    );

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (result['success'] == true) {
      _showSuccessAndNavigate();
    } else {
      _handleRegistrationError(result);
    }
  }

  void _showSuccessAndNavigate() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('¡Registro exitoso!'),
        backgroundColor: Colors.green,
      ),
    );

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/login',
      (route) => false,
      arguments: {
        'registeredEmail': _emailController.text,
      },
    );
  }

  void _handleRegistrationError(Map<String, dynamic> result) {
    String errorMessage = result['message'] ?? 'Error en el registro';
    
    if (result['errors'] != null) {
      final errors = result['errors'] as Map<String, dynamic>;
      errorMessage = errors.values.first.join('\n');
    }

    setState(() => _errorMessage = errorMessage);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registro de Usuario'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildNameField(),
              const SizedBox(height: 16),
              _buildApellidoPaternoField(),
              const SizedBox(height: 16),
              _buildApellidoMaternoField(),
              const SizedBox(height: 16),
              _buildMatriculaField(),
              const SizedBox(height: 16),
              _buildCarreraDropdown(),
              const SizedBox(height: 16),
              _buildEmailField(),
              const SizedBox(height: 16),
              _buildPasswordField(),
              const SizedBox(height: 16),
              _buildConfirmPasswordField(),
              const SizedBox(height: 24),
              if (_errorMessage.isNotEmpty) _buildErrorText(),
              _buildRegisterButton(),
              const SizedBox(height: 16),
              _buildLoginLink(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNameField() {
    return TextFormField(
      controller: _nameController,
      decoration: const InputDecoration(
        labelText: 'Nombre(s)',
        prefixIcon: Icon(Icons.person),
        border: OutlineInputBorder(),
      ),
      validator: (value) => value?.isEmpty ?? true ? 'Ingrese su nombre' : null,
    );
  }

  Widget _buildApellidoPaternoField() {
    return TextFormField(
      controller: _apellidoPaternoController,
      decoration: const InputDecoration(
        labelText: 'Apellido Paterno',
        prefixIcon: Icon(Icons.person_outline),
        border: OutlineInputBorder(),
      ),
      validator: (value) => value?.isEmpty ?? true ? 'Ingrese su apellido paterno' : null,
    );
  }

  Widget _buildApellidoMaternoField() {
    return TextFormField(
      controller: _apellidoMaternoController,
      decoration: const InputDecoration(
        labelText: 'Apellido Materno',
        prefixIcon: Icon(Icons.person_outline),
        border: OutlineInputBorder(),
      ),
      validator: (value) => value?.isEmpty ?? true ? 'Ingrese su apellido materno' : null,
    );
  }

  Widget _buildMatriculaField() {
    return TextFormField(
      controller: _matriculaController,
      decoration: const InputDecoration(
        labelText: 'Matrícula',
        prefixIcon: Icon(Icons.confirmation_number),
        border: OutlineInputBorder(),
      ),
      keyboardType: TextInputType.number,
      validator: (value) {
        if (value?.isEmpty ?? true) return 'Ingrese su matrícula';
        if (!RegExp(r'^\d+$').hasMatch(value!)) return 'Solo números permitidos';
        return null;
      },
    );
  }

  Widget _buildCarreraDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedCarrera,
      decoration: const InputDecoration(
        labelText: 'Carrera',
        prefixIcon: Icon(Icons.school),
        border: OutlineInputBorder(),
      ),
      items: _carreras.map((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(value),
        );
      }).toList(),
      onChanged: (String? newValue) {
        setState(() => _selectedCarrera = newValue);
      },
      validator: (value) => value == null ? 'Seleccione su carrera' : null,
    );
  }

  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      decoration: const InputDecoration(
        labelText: 'Correo Electrónico',
        prefixIcon: Icon(Icons.email),
        border: OutlineInputBorder(),
      ),
      keyboardType: TextInputType.emailAddress,
      validator: (value) {
        if (value?.isEmpty ?? true) return 'Ingrese su email';
        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value!)) {
          return 'Ingrese un email válido';
        }
        return null;
      },
    );
  }

  Widget _buildPasswordField() {
    return TextFormField(
      controller: _passwordController,
      decoration: const InputDecoration(
        labelText: 'Contraseña',
        prefixIcon: Icon(Icons.lock),
        border: OutlineInputBorder(),
      ),
      obscureText: true,
      validator: (value) {
        if (value?.isEmpty ?? true) return 'Ingrese una contraseña';
        if (value!.length < 8) return 'Mínimo 8 caracteres';
        return null;
      },
    );
  }

  Widget _buildConfirmPasswordField() {
    return TextFormField(
      controller: _confirmPasswordController,
      decoration: const InputDecoration(
        labelText: 'Confirmar Contraseña',
        prefixIcon: Icon(Icons.lock_outline),
        border: OutlineInputBorder(),
      ),
      obscureText: true,
      validator: (value) {
        if (value != _passwordController.text) {
          return 'Las contraseñas no coinciden';
        }
        return null;
      },
    );
  }

  Widget _buildErrorText() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        _errorMessage,
        style: const TextStyle(color: Colors.red, fontSize: 16),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildRegisterButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _submitForm,
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: _isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text(
                'REGISTRARSE',
                style: TextStyle(fontSize: 16),
              ),
      ),
    );
  }

  Widget _buildLoginLink() {
    return TextButton(
      onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
      child: const Text(
        '¿Ya tienes cuenta? Inicia Sesión',
        style: TextStyle(fontSize: 16),
      ),
    );
  }
}