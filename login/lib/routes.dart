import 'package:flutter/material.dart';
import 'page/AdminLogin.dart';
import 'page/AdminDashboard.dart';
import 'page/AdminHome.dart';
import 'page/AdminDepartamentos.dart';
import 'page/AdminAreas.dart';
import 'page/AdminAlumnos.dart';
import 'page/AsignarAlumno.dart';
import 'page/AlumnosDepartamento.dart';
import 'page/login.dart';
import 'page/Welcome.dart';
import 'page/Inicio.dart';
import 'page/RegistrarHoras.dart';
import 'page/Registrate.dart';

class Routes {
  static Map<String, WidgetBuilder> getRoutes() {
    return {
      LoginScreen.routeName: (context) => const LoginScreen(),
      WelcomeScreen.routeName: (context) {
        final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
        return WelcomeScreen(
          userData: args?['userData'] ?? {},
        );
      },
      Registrarte.routeName: (context) => const Registrarte(),
      RegistrarHorasScreen.routeName: (context) {
        final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
        return RegistrarHorasScreen(
          alumnoId: args?['alumnoId'] ?? '',
          token: args?['token'] ?? '',
          userName: args?['userName'],
          userEmail: args?['userEmail'],
          alumno: args?['alumno'],
        );
      },
      AdminLoginScreen.routeName: (context) => const AdminLoginScreen(),
      AdminDashboardScreen.routeName: (context) => const AdminDashboardScreen(),
      AdminHomeScreen.routeName: (context) {
        final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
        return AdminHomeScreen(token: args?['token'] ?? '');
      },
      AdminDepartamentosScreen.routeName: (context) {
        final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
        return AdminDepartamentosScreen(token: args?['token'] ?? '');
      },
      AdminAreasScreen.routeName: (context) {
        final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
        return AdminAreasScreen(token: args?['token'] ?? '');
      },
      AdminAlumnosScreen.routeName: (context) {
        final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
        return AdminAlumnosScreen(token: args?['token'] ?? '');
      },
      AsignarAlumnoScreen.routeName: (context) {
        final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
        return AsignarAlumnoScreen(
          alumno: args?['alumno'] ?? {},
          token: args?['token'] ?? '',
        );
      },
      AlumnosDepartamentoScreen.routeName: (context) {
        final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
        return AlumnosDepartamentoScreen(
          departamento: args?['departamento'] ?? {},
          token: args?['token'] ?? '',
        );
      },
    };
  }
} 