import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:sig_proyecto/models/dataset.dart';
import 'package:sig_proyecto/server.dart';

class DatasetService extends ChangeNotifier {
  List<Dataset> datasets = [];
  bool isLoading = true;
  final Server servidor = Server();
  final _storage = const FlutterSecureStorage(); // <- para leer user_id

  /// Cargar datasets del usuario automáticamente
  Future<List<Dataset>> loadDatasets() async {
    isLoading = true;
    datasets = [];
    notifyListeners();

    try {
      // Leer el user_id guardado en login
      final userId = await _storage.read(key: 'user_id');
      if (userId == null) {
        throw Exception('Usuario no logeado: no existe user_id');
      }

      final uri = Uri.parse('${servidor.baseURL}ingestion/api/datasets/$userId/');

      final resp = await http.get(
        uri,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
      );

      if (resp.statusCode == 200) {
        final jsonResponse = json.decode(utf8.decode(resp.bodyBytes));
        datasets = Dataset.listFromJson(jsonResponse);
      } else {
        throw Exception('Error al cargar datasets: ${resp.statusCode}');
      }
    } catch (e) {
      throw Exception('Error en la conexión: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }

    return datasets;
  }
}
