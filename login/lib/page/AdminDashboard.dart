import 'package:flutter/material.dart';
import 'AdminDepartamentos.dart';
import 'AdminAreas.dart';
import 'AdminAlumnos.dart';
import 'AdminLogin.dart';
import 'AdminHome.dart';
import 'AdminPlanes.dart';
import 'DrawerAdmin.dart';

class AdminDashboardScreen extends StatefulWidget {
  static const routeName = '/admin-dashboard';

  const AdminDashboardScreen({Key? key}) : super(key: key);

  @override
  _AdminDashboardScreenState createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedIndex = 0;
  late Map<String, dynamic> _userData;
  late String _token;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    
    if (args != null) {
      try {
        _userData = args['user'] ?? {};
        _token = args['token']?.toString() ?? '';
      } catch (e) {
        _userData = {};
        _token = '';
        Navigator.pushReplacementNamed(context, AdminLoginScreen.routeName);
      }
    } else {
      _userData = {};
      _token = '';
      Navigator.pushReplacementNamed(context, AdminLoginScreen.routeName);
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _cerrarSesion() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro de que deseas cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, AdminLoginScreen.routeName);
            },
            child: const Text(
              'Cerrar Sesión',
              style: TextStyle(color: Color(0xFFF44336)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> _pages = [
      AdminHomeScreen(token: _token),
      AdminDepartamentosScreen(token: _token),
      AdminAreasScreen(token: _token),
      AdminAlumnosScreen(token: _token),
      AdminPlanesScreen(token: _token),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Panel de Administración',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF2196F3),
        automaticallyImplyLeading: false,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      drawer: DrawerAdmin(
        userData: _userData,
        cerrarSesion: _cerrarSesion,
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Inicio',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.business),
              label: 'Departamentos',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.category),
              label: 'Áreas',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people),
              label: 'Alumnos',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.assignment),
              label: 'Planes',
            ),
          ],
          currentIndex: _selectedIndex,
          selectedItemColor: const Color(0xFF2196F3),
          unselectedItemColor: const Color(0xFF757575),
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
          type: BottomNavigationBarType.fixed,
          onTap: _onItemTapped,
        ),
      ),
    );
  }
} 