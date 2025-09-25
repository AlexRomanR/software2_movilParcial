class Dataset {
  final int id;
  final String name;
  final String schema;
  final String table;
  final DateTime createdAt;

  Dataset({
    required this.id,
    required this.name,
    required this.schema,
    required this.table,
    required this.createdAt,
  });

  // Método para convertir a Map (si necesitas enviar datos)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'schema': schema,
      'table': table,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Método para crear un Dataset desde un Map
  factory Dataset.fromMap(Map<String, dynamic> map) {
    return Dataset(
      id: map['id'] ?? 0,
      name: map['name'] ?? '',
      schema: map['schema'] ?? '',
      table: map['table'] ?? '',
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  // Método para crear una lista de Datasets desde la respuesta de la API
  static List<Dataset> listFromJson(Map<String, dynamic> json) {
    final List<dynamic> data = json['datasets'] ?? [];
    return data.map((e) => Dataset.fromMap(e)).toList();
  }
}
