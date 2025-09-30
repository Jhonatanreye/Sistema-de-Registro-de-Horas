import 'package:flutter/material.dart';
import 'Welcome.dart';
import 'HorasRegistradas.dart';
import 'login.dart';

class DrawerMenu extends StatelessWidget {
  final String? userName;
  final String? userEmail;
  final String? alumnoId;
  final String? token;
  final Map<String, dynamic>? alumno;

  const DrawerMenu({
    Key? key,
    this.userName,
    this.userEmail,
    this.alumnoId,
    this.token,
    this.alumno,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: Colors.white,
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF2C3E50),
                      const Color(0xFF2C3E50).withOpacity(0.8),
                    ],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: CircleAvatar(
                          radius: 50,
                          backgroundColor: const Color(0xFF3498DB).withOpacity(0.1),
                          child: Icon(
                            Icons.person,
                            size: 50,
                            color: const Color(0xFF3498DB),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        userName ?? 'Usuario',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        userEmail ?? 'Email no disponible',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _buildMenuItem(
                context,
                icon: Icons.home,
                title: 'Inicio',
                onTap: () {
                  final userData = {
                    'name': userName,
                    'email': userEmail,
                    'token': token,
                    'alumno': alumno,
                    'id': alumnoId,
                  };
                  
                  Navigator.pop(context);
                  Navigator.pushReplacementNamed(
                    context,
                    WelcomeScreen.routeName,
                    arguments: {
                      'userData': userData,
                    },
                  );
                },
              ),
              _buildMenuItem(
                context,
                icon: Icons.history,
                title: 'Horas Registradas',
                onTap: () {
                  final userData = {
                    'name': userName,
                    'email': userEmail,
                    'token': token,
                    'alumno': alumno,
                    'id': alumnoId,
                  };
                  
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => HorasRegistradasScreen(
                        alumnoId: alumno?['id']?.toString() ?? '',
                        token: token ?? '',
                        userName: userName,
                        userEmail: userEmail,
                        alumno: alumno,
                      ),
                    ),
                  ).then((_) {
                    if (context.mounted) {
                      Navigator.pushReplacementNamed(
                        context,
                        WelcomeScreen.routeName,
                        arguments: {
                          'userData': userData,
                        },
                      );
                    }
                  });
                },
              ),
              const Divider(height: 1),
              _buildMenuItem(
                context,
                icon: Icons.logout,
                title: 'Cerrar Sesión',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushReplacementNamed(context, LoginScreen.routeName);
                },
                isLogout: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isLogout = false,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isLogout
              ? Colors.red.shade50
              : const Color(0xFF3498DB).withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: isLogout
              ? Colors.red
              : const Color(0xFF3498DB),
          size: 24,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: isLogout
              ? Colors.red
              : const Color(0xFF2C3E50),
        ),
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}