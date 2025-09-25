import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:sig_proyecto/models/diagrama.dart';
import 'package:sig_proyecto/server.dart';

class DiagramaService extends ChangeNotifier {
  List<Diagrama> diagramas = [];
  bool isLoading = true;
  final Server servidor = Server();
  final _storage = const FlutterSecureStorage(); // Para leer user_id

  /// Cargar diagramas para un dataset específico
  Future<List<Diagrama>> loadDiagramas(int dataSourceId) async {
    isLoading = true;
    diagramas = [];
    notifyListeners();

    try {
      // Leer user_id para validar que hay sesión
      final userId = await _storage.read(key: 'user_id');
      if (userId == null) {
        throw Exception('Usuario no logeado: no existe user_id');
      }

      // Endpoint para obtener diagramas del dataset
      final uri = Uri.parse('${servidor.baseURL}ingestion/api/diagramas/$dataSourceId/');

      final resp = await http.get(
        uri,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
      );

if (resp.statusCode == 200) {
  final body = utf8.decode(resp.bodyBytes);

  // Verificar si la respuesta empieza con '{' o '[' para JSON válido
  if (body.trim().startsWith('{') || body.trim().startsWith('[')) {
    final jsonResponse = json.decode(body);
    diagramas = Diagrama.listFromJson(jsonResponse["diagramas"]);
  } else {
    throw Exception("El servidor no devolvió JSON válido: \n\n$body");
  }
} else {
  throw Exception('Error al cargar diagramas: ${resp.statusCode}');
}

    } catch (e) {
      throw Exception('Error en la conexión: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }

    return diagramas;
  }
}
