class Diagrama {
  final int id;
  final String title;
  final String description;
  final String chartType;
  final Map<String, dynamic> chartData;

  Diagrama({
    required this.id,
    required this.title,
    required this.description,
    required this.chartType,
    required this.chartData,
  });

  factory Diagrama.fromJson(Map<String, dynamic> json) {
    return Diagrama(
      id: json['id'],
      title: json['title'],
      description: json['description'] ?? '',
      chartType: json['chart_type'] ?? 'bar',
      chartData: json['chart_data'] ?? {},
    );
  }

  static List<Diagrama> listFromJson(List<dynamic> list) {
    return list.map((e) => Diagrama.fromJson(e)).toList();
  }
}
