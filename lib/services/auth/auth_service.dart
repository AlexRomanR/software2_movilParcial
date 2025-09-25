import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import 'package:sig_proyecto/models/user.dart';
import 'package:sig_proyecto/services/server.dart'; // Asegúrate que este es 'Servidor' o 'Server' consistentemente

class AuthService extends ChangeNotifier {
  bool _isloggedIn = false;
  User? _user;
  String? _token;

  bool get authentificate => _isloggedIn;
  User get user => _user!;

  final _storage = const FlutterSecureStorage();
  final Servidor servidor = Servidor(); // o Server si así se llama tu clase

  Future<String> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('${servidor.baseURL}/api/login/'), // cuida el slash
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username, 'password': password}),
      );

      if (response.statusCode != 200) {
        return 'Error en el servidor: ${response.statusCode}';
      }

      final data = jsonDecode(response.body);
      if (data['status'] != 'ok') {
        return 'Credenciales inválidas';
      }

      // Mapear usuario (viene en top-level: user, email, id)
      _user = User.fromLoginResponse(data);
      _isloggedIn = true;

      // Guardar en SecureStorage para otras pantallas/servicios
      await _storage.write(key: 'user_id', value: _user!.id.toString());
      await _storage.write(key: 'username', value: _user!.username);
      if (_user!.email != null) {
        await _storage.write(key: 'email', value: _user!.email!);
      }

      notifyListeners();
      return 'Login exitoso';
    } catch (e) {
      return 'Error de conexión';
    }
  }

  /// Para restaurar sesión al abrir la app
  Future<bool> restoreSession() async {
    final id = await _storage.read(key: 'user_id');
    final username = await _storage.read(key: 'username');
    final email = await _storage.read(key: 'email');

    if (id != null && username != null) {
      _user = User(
        id: int.tryParse(id) ?? 0,
        username: username,
        email: email,
      );
      _isloggedIn = true;
      notifyListeners();
      return true;
    }
    return false;
  }

  void logut() async {
    _user = null;
    _isloggedIn = false;

    await _storage.delete(key: 'user_id');
    await _storage.delete(key: 'username');
    await _storage.delete(key: 'email');
    await _storage.delete(key: 'token'); // por si en el futuro usas JWT

    notifyListeners();
  }
}
