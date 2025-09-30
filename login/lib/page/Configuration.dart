// ignore: file_names
import 'package:flutter/material.dart';
import 'package:login/page/drawerMenu.dart';

// ignore: use_key_in_widget_constructors
class ConfigurationPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Configuración'),
      ),
      drawer: DrawerMenu(),
      body: Center(
        child: Text('Estás en la página de configuración'),
      ),
    );
  }
}