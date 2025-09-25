import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sig_proyecto/services/api/diagramaService.dart';
import 'package:sig_proyecto/models/diagrama.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:math' as math;
class DatasetGraficos extends StatefulWidget {
  final int dataSourceId;
  const DatasetGraficos({Key? key, required this.dataSourceId}) : super(key: key);

  @override
  _DatasetGraficosState createState() => _DatasetGraficosState();
}

class _DatasetGraficosState extends State<DatasetGraficos> {
  late DiagramaService diagramaService;

  @override
  void initState() {
    super.initState();
    diagramaService = DiagramaService();
    _loadDiagramas();
  }

  Future<void> _loadDiagramas() async {
    await diagramaService.loadDiagramas(widget.dataSourceId);
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<DiagramaService>.value(
      value: diagramaService,
      child: Consumer<DiagramaService>(
        builder: (context, service, child) {
          if (service.isLoading) {
            return Scaffold(
              body: Container(
                decoration: _bgGradient(),
                child: const Center(child: CircularProgressIndicator(color: Colors.white)),
              ),
            );
          }

          return Scaffold(
            extendBodyBehindAppBar: true,
            appBar: AppBar(
              title: const Text("Gráficos del Dataset"),
              foregroundColor: Colors.white,
              backgroundColor: Colors.transparent,
              elevation: 0,
              flexibleSpace: Container(decoration: _appbarGradient()),
            ),
            body: Container(
              decoration: _bgGradient(),
              child: SafeArea(
                child: service.diagramas.isEmpty
                    ? const Center(
                        child: Text(
                          "No hay diagramas para este dataset",
                          style: TextStyle(color: Colors.white70, fontSize: 16),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                        itemCount: service.diagramas.length,
                        itemBuilder: (context, index) {
                          final diagrama = service.diagramas[index];

                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: Colors.white.withOpacity(0.25), width: 1.2),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Título + chips
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        diagrama.title,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    _ChipBadge(
                                      label: _prettyChartType(diagrama.chartType),
                                      color: Colors.orange.shade300.withOpacity(0.85),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                               

                                if (diagrama.description.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    diagrama.description,
                                    style: TextStyle(color: Colors.white.withOpacity(0.9)),
                                  ),
                                ],

                                const SizedBox(height: 16),
                                // Chart
                                SizedBox(
                                  height: _suggestedHeight(diagrama.chartType),
                                  child: _ChartRenderer(diagrama: diagrama),
                                ),
                                const SizedBox(height: 12),
                                _Legend(diagrama: diagrama),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ),
          );
        },
      ),
    );
  }

  BoxDecoration _bgGradient() => BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.fromARGB(255, 7, 32, 70),
            Color.fromARGB(255, 11, 48, 85),
            Color.fromARGB(255, 51, 14, 61),
            const Color.fromARGB(255, 54, 14, 78),
          ],
          stops: const [0.0, 0.3, 0.7, 1.0],
        ),
      );

  BoxDecoration _appbarGradient() => BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade600.withOpacity(0.9), Colors.purple.shade600.withOpacity(0.9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      );

  double _suggestedHeight(String type) {
    switch (type) {
      case 'radar':
        return 320;
      case 'pie':
      case 'doughnut':
        return 280;
      case 'scatter':
        return 260;
      default:
        return 260;
    }
  }

  static String _prettyChartType(String raw) {
    switch (raw) {
      case 'bar':
        return 'Barras';
      case 'line':
        return 'Líneas';
      case 'area':
        return 'Área';
      case 'pie':
        return 'Pie';
      case 'doughnut':
        return 'Dona';
      case 'scatter':
        return 'Dispersión';
      case 'radar':
        return 'Radar';
      default:
        return raw;
    }
  }


}

class _ChipBadge extends StatelessWidget {
  final String label;
  final Color color;
  const _ChipBadge({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 10)],
      ),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12),
      ),
    );
  }
}

/// ---------------------- CHART RENDERER (tu lógica original) ----------------------
class _ChartRenderer extends StatelessWidget {
  final Diagrama diagrama;
  const _ChartRenderer({Key? key, required this.diagrama}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final cd = diagrama.chartData ?? {};
    final labels = (cd['labels'] as List?)?.map((e) => e.toString()).toList() ?? <String>[];
    final datasets = (cd['datasets'] as List?)?.cast<Map<String, dynamic>>() ?? const <Map<String, dynamic>>[];
    if (datasets.isEmpty) return const Center(child: Text('Sin datos', style: TextStyle(color: Colors.white)));

    switch (diagrama.chartType) {
      case 'bar':
        return _buildBar(labels, datasets);
      case 'line':
        return _buildLineOrArea(labels, datasets, fill: false);
      case 'area':
        return _buildLineOrArea(labels, datasets, fill: true);
      case 'pie':
        return _buildPieOrDoughnut(labels, datasets.first, centerSpaceRadius: 0);
      case 'doughnut':
        return _buildPieOrDoughnut(labels, datasets.first, centerSpaceRadius: 48);
      case 'scatter':
        return _buildScatter(datasets.first);
      case 'radar':
        return _buildRadar(labels, datasets.first);
      default:
        return const Center(child: Text('Tipo de gráfico no soportado', style: TextStyle(color: Colors.white)));
    }
  }

  // ----------------- BARRAS (multi-series) -----------------
  Widget _buildBar(List<String> labels, List<Map<String, dynamic>> datasets) {
    final groupCount = labels.length;
    final seriesCount = datasets.length;

    double maxY = 0;
    for (final ds in datasets) {
      final vs = ((ds['data'] as List?) ?? const []).map((e) => _toDouble(e)).toList();
      if (vs.isNotEmpty) {
        final localMax = vs.reduce((a, b) => a > b ? a : b);
        if (localMax > maxY) maxY = localMax;
      }
    }
    maxY = maxY * 1.2;
    if (maxY == 0) maxY = 1;

    final seriesColors = <Color>[
      for (var i = 0; i < seriesCount; i++)
        (_parseColors(datasets[i]['backgroundColor']).firstOrNull ?? Colors.primaries[i % Colors.primaries.length])
    ];

    final groupData = <BarChartGroupData>[];
    for (var x = 0; x < groupCount; x++) {
      final rods = <BarChartRodData>[];
      for (var s = 0; s < seriesCount; s++) {
        final vs = ((datasets[s]['data'] as List?) ?? const []).map((e) => _toDouble(e)).toList();
        final v = (x < vs.length) ? vs[x] : 0.0;
        rods.add(
          BarChartRodData(
            toY: v,
            width: seriesCount == 1 ? 18 : (36.0 / seriesCount),
            color: seriesColors[s],
            borderRadius: BorderRadius.circular(6),
          ),
        );
      }
      groupData.add(BarChartGroupData(x: x, barRods: rods, barsSpace: 6));
    }

    return BarChart(
      BarChartData(
        maxY: maxY,
        gridData: FlGridData(show: true, drawVerticalLine: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28, // ← antes tenías 36, reduce un poco
              getTitlesWidget: (value, meta) => SideTitleWidget(
                axisSide: meta.axisSide,
                space: 10, // ← controla el espacio entre texto y eje
                child: Text(
                  value.toInt().toString(),
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ),
          ),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              reservedSize: 44,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i < 0 || i >= labels.length) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(labels[i], style: const TextStyle(fontSize: 10, color: Colors.white), overflow: TextOverflow.ellipsis),
                );
              },
            ),
          ),
        ),
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            tooltipBgColor: Colors.black87,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final label = (group.x >= 0 && group.x < labels.length) ? labels[group.x] : '${group.x}';
              String serieName = '';
              if (datasets.length > 1) {
                final sLabel = datasets.length > rodIndex ? (datasets[rodIndex]['label'] ?? datasets[rodIndex]['name']) : null;
                if (sLabel != null) serieName = ' · ${sLabel.toString()}';
              }
              return BarTooltipItem(
                '$label$serieName: ${rod.toY}',
                const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              );
            },
          ),
        ),
        barGroups: groupData,
      ),
    );
  }

  // ----------------- LINE/ÁREA (multi-series) -----------------

Widget _buildLineOrArea(List<String> labels, List<Map<String, dynamic>> datasets, {required bool fill}) {
  final bars = <LineChartBarData>[];
  double maxY = 0;

  for (var s = 0; s < datasets.length; s++) {
    final ds = datasets[s];
    final values = ((ds['data'] as List?) ?? const []).map((e) => _toDouble(e)).toList();
    if (values.isNotEmpty) {
      final localMax = values.reduce((a, b) => a > b ? a : b);
      if (localMax > maxY) maxY = localMax;
    }
    final color = _parseColors(ds['borderColor']).firstOrNull ?? Colors.primaries[s % Colors.primaries.length];

    bars.add(
      LineChartBarData(
        spots: [for (var i = 0; i < values.length; i++) FlSpot(i.toDouble(), values[i])],
        isCurved: true,
        color: color,
        barWidth: 3,
        dotData: FlDotData(show: false),
        belowBarData: BarAreaData(show: fill, color: color.withOpacity(0.18)),
      ),
    );
  }

  if (maxY == 0) maxY = 1;

  // 🔹 Calculamos intervalos limpios y redondeados
  final divisions = 4;
  final interval = (maxY / divisions).ceilToDouble();

  return LineChart(
    LineChartData(
      minY: 0,
      maxY: maxY * 1.2,
      gridData: FlGridData(show: true),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 32,
            interval: interval, // 🔹 intervalo limpio
            getTitlesWidget: (value, meta) {
              // 🔹 Mostrar solo múltiplos exactos del intervalo
              if (value % interval != 0 && value != maxY) {
                return const SizedBox.shrink();
              }
              return SideTitleWidget(
                axisSide: meta.axisSide,
                space: 10,
                child: Text(
                  value.toInt().toString(),
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              );
            },
          ),
        ),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            reservedSize: 44,
            showTitles: true,
            interval: 1,
            getTitlesWidget: (value, meta) {
              final i = value.toInt();
              if (i < 0 || i >= labels.length) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(labels[i], style: const TextStyle(fontSize: 10, color: Colors.white), overflow: TextOverflow.ellipsis),
              );
            },
          ),
        ),
      ),
      lineTouchData: LineTouchData(
        enabled: true,
        touchTooltipData: LineTouchTooltipData(
          tooltipBgColor: Colors.black87,
          getTooltipItems: (touchedSpots) {
            return touchedSpots.map((spot) {
              final idx = spot.x.toInt();
              final label = (idx >= 0 && idx < labels.length) ? labels[idx] : '${spot.x}';
              String serieName = '';
              final barIndex = bars.indexOf(spot.bar);
              if (barIndex >= 0) {
                final sLabel = (datasets[barIndex]['label'] ?? datasets[barIndex]['name']);
                if (sLabel != null) serieName = ' · ${sLabel.toString()}';
              }
              return LineTooltipItem(
                '$label$serieName: ${spot.y}',
                const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              );
            }).toList();
          },
        ),
      ),
      lineBarsData: bars,
    ),
  );
}

  // ----------------- PIE/DONUT con overlay custom -----------------
  Widget _buildPieOrDoughnut(
    List<String> labels,
    Map<String, dynamic> dataset, {
    required double centerSpaceRadius,
  }) {
    final values = ((dataset['data'] as List?) ?? const []).map((e) => _toDouble(e)).toList();
    final colors = _parseColors(dataset['backgroundColor']);

    return _PieDonutWithOverlay(
      labels: labels,
      values: values,
      colors: colors.isNotEmpty
          ? colors
          : List<Color>.generate(values.length, (i) => Colors.primaries[i % Colors.primaries.length]),
      centerSpaceRadius: centerSpaceRadius,
    );
  }

  // ----------------- SCATTER -----------------
  Widget _buildScatter(Map<String, dynamic> dataset) {
    final values = ((dataset['data'] as List?) ?? const []).map((e) => _toDouble(e)).toList();
    final spots = <ScatterSpot>[for (var i = 0; i < values.length; i++) ScatterSpot(i.toDouble(), values[i])];

    final maxX = (values.isEmpty ? 0 : (values.length - 1)).toDouble();
    final maxY = values.isEmpty ? 0 : values.reduce((a, b) => a > b ? a : b);

    return ScatterChart(
      ScatterChartData(
        scatterSpots: spots,
        minX: 0,
        maxX: maxX == 0 ? 1 : maxX,
        minY: 0,
        maxY: maxY == 0 ? 1 : maxY * 1.2,
        gridData: FlGridData(show: true),
    titlesData: FlTitlesData(
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          getTitlesWidget: (value, meta) => Text(
            value.toInt().toString(),
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
          reservedSize: 28,
        ),
      ),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          getTitlesWidget: (value, meta) => Text(
            value.toInt().toString(),
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
          reservedSize: 28,
        ),
      ),
      rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
    ),
        borderData: FlBorderData(show: false),
        
        scatterTouchData: ScatterTouchData(
          enabled: true,
          handleBuiltInTouches: true,
          touchTooltipData: ScatterTouchTooltipData(
            tooltipBgColor: Colors.black87,
            getTooltipItems: (s) {
              final idx = s.x.toInt();
              return ScatterTooltipItem(
                '$idx: ${s.y}',
                textStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              );
            },
          ),
        ),
      ),
    );
  }

  // ----------------- RADAR -----------------
// ----------------- RADAR con overlay custom y textos blancos -----------------
Widget _buildRadar(List<String> labels, Map<String, dynamic> dataset) {
  final values = ((dataset['data'] as List?) ?? const []).map((e) => _toDouble(e)).toList();
  final color = _parseColors(dataset['borderColor']).firstOrNull ?? Colors.blue;

  return _RadarWithOverlay(
    labels: labels,
    values: values,
    color: color,
  );
}



  // Helpers
  static double _toDouble(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    final s = v.toString().replaceAll(',', '.');
    return double.tryParse(s) ?? 0.0;
  }

  static List<Color> _parseColors(dynamic any) {
    if (any is List) {
      return any.map((e) => _hexToColor(e?.toString() ?? '')).whereType<Color>().toList();
    }
    if (any is String) {
      final c = _hexToColor(any);
      return c == null ? [] : [c];
    }
    return [];
  }

  static Color? _hexToColor(String hex) {
    if (hex.isEmpty) return null;
    var h = hex.trim();
    if (h.startsWith('#')) h = h.substring(1);
    if (h.length == 6) h = 'FF$h';
    if (h.length != 8) return null;
    final val = int.tryParse(h, radix: 16);
    if (val == null) return null;
    return Color(val);
  }
}

/// Leyenda simple
class _Legend extends StatelessWidget {
  final Diagrama diagrama;
  const _Legend({super.key, required this.diagrama});

  @override
  Widget build(BuildContext context) {
    final cd = diagrama.chartData ?? {};
    final labels = (cd['labels'] as List?)?.map((e) => e.toString()).toList() ?? <String>[];
    final datasets = (cd['datasets'] as List?)?.cast<Map<String, dynamic>>() ?? const <Map<String, dynamic>>[];
    if (labels.isEmpty || datasets.isEmpty) return const SizedBox.shrink();

    final colors = _parseColors(datasets.first['backgroundColor']);
    if (colors.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: List.generate(labels.length, (i) {
        final c = colors[i % colors.length];
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 12, height: 12, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Text(labels[i], style: const TextStyle(fontSize: 12, color: Colors.white)),
          ],
        );
      }),
    );
  }

  static List<Color> _parseColors(dynamic any) {
    if (any is List) {
      return any.map((e) => _hexToColor(e?.toString() ?? '')).whereType<Color>().toList();
    }
    if (any is String) {
      final c = _hexToColor(any);
      return c == null ? [] : [c];
    }
    return [];
  }

  static Color? _hexToColor(String hex) {
    if (hex.isEmpty) return null;
    var h = hex.trim();
    if (h.startsWith('#')) h = h.substring(1);
    if (h.length == 6) h = 'FF$h';
    if (h.length != 8) return null;
    final val = int.tryParse(h, radix: 16);
    if (val == null) return null;
    return Color(val);
  }
}

/// Pie/Donut con overlay custom “label: valor”
class _PieDonutWithOverlay extends StatefulWidget {
  final List<String> labels;
  final List<double> values;
  final List<Color> colors;
  final double centerSpaceRadius;

  const _PieDonutWithOverlay({
    Key? key,
    required this.labels,
    required this.values,
    required this.colors,
    required this.centerSpaceRadius,
  }) : super(key: key);

  @override
  State<_PieDonutWithOverlay> createState() => _PieDonutWithOverlayState();
}

class _PieDonutWithOverlayState extends State<_PieDonutWithOverlay> {
  Offset? _pos;
  String? _text;
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    final sections = <PieChartSectionData>[
      for (var i = 0; i < widget.values.length; i++)
        PieChartSectionData(
          value: widget.values[i],
          color: widget.colors[i % widget.colors.length],
          title: '${widget.values[i]}',
          titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
          radius: 90,
        ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        final maxH = constraints.maxHeight;

        final left = _pos == null ? 0.0 : (_pos!.dx + 10).clamp(8.0, maxW - 8.0);
        final top  = _pos == null ? 0.0 : (_pos!.dy - 10).clamp(8.0, maxH - 8.0);

        return Stack(
          clipBehavior: Clip.none,
          children: [
            PieChart(
              PieChartData(
                sections: sections,
                centerSpaceRadius: widget.centerSpaceRadius,
                sectionsSpace: 2,
                borderData: FlBorderData(show: false),
                pieTouchData: PieTouchData(
                  touchCallback: (event, pieTouchResponse) {
                    if (!event.isInterestedForInteractions ||
                        pieTouchResponse == null ||
                        pieTouchResponse.touchedSection == null) {
                      setState(() => _visible = false);
                      return;
                    }

                    final i = pieTouchResponse.touchedSection!.touchedSectionIndex;
                    if (i < 0 || i >= widget.values.length) {
                      setState(() => _visible = false);
                      return;
                    }

                    final label = (i < widget.labels.length) ? widget.labels[i] : '$i';
                    final value = widget.values[i];

                    setState(() {
                      _pos = event.localPosition;
                      _text = '$label: ${_formatNumber(value)}';
                      _visible = true;
                    });
                  },
                ),
              ),
            ),
            if (_visible && _pos != null)
              Positioned(left: left, top: top, child: _TooltipBubble(text: _text!)),
          ],
        );
      },
    );
  }

  String _formatNumber(double v) {
    if (v == v.roundToDouble()) return v.toStringAsFixed(0);
    return v.toStringAsFixed(2);
  }
}

class _TooltipBubble extends StatelessWidget {
  final String text;
  const _TooltipBubble({Key? key, required this.text}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6)],
        ),
        child: Text(
          text,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12),
        ),
      ),
    );
  }
}

class _RadarWithOverlay extends StatefulWidget {
  final List<String> labels;
  final List<double> values;
  final Color color;

  const _RadarWithOverlay({
    Key? key,
    required this.labels,
    required this.values,
    required this.color,
  }) : super(key: key);

  @override
  State<_RadarWithOverlay> createState() => _RadarWithOverlayState();
}

  class _RadarWithOverlayState extends State<_RadarWithOverlay> {
    Offset? _pos;      // posición local del toque
    String? _text;     // "label: valor"
    bool _visible = false;

    // Calcula el índice del eje (sector) a partir de la posición tocada
  int _sectorIndexFromPosition(Size size, Offset localPos) {
    final n = widget.labels.length;
    if (n == 0) return -1;

    final center = Offset(size.width / 2, size.height / 2);
    final v = localPos - center;

    // ángulo base en radianes usando coordenadas de canvas (y hacia abajo)
    // alpha = atan2(dy, dx), normalizado a [0, 2π)
    double alpha = math.atan2(v.dy, v.dx);
    if (alpha < 0) alpha += 2 * math.pi;

    // Queremos 0° en la PARTE SUPERIOR y avanzar en sentido HORARIO.
    // Top (0, -r) → 0 rad: phi = alpha + π/2
    double phi = alpha + math.pi / 2;
    phi = phi % (2 * math.pi);

    // Tamaño del sector
    final sectorAngle = (2 * math.pi) / n;

    // Centrar el sector sumando la mitad del ancho antes de hacer floor
    int idx = ((phi + sectorAngle / 2) / sectorAngle).floor();

    // Si tu radar de FLChart empieza "corridito" un eje, ajusta aquí:
    const indexOffset = 0; // prueba con 0, 1 o -1 según tu orden real
    idx = (idx + indexOffset) % n;
    if (idx < 0) idx += n;

    return idx;
  }


  void _handleDownOrMove(Offset localPos, Size size) {
    if (widget.labels.isEmpty || widget.values.isEmpty) {
      setState(() => _visible = false);
      return;
    }

    final idx = _sectorIndexFromPosition(size, localPos);
    if (idx < 0 || idx >= widget.values.length) {
      setState(() => _visible = false);
      return;
    }

    final label = widget.labels[idx];
    final value = widget.values[idx];
    setState(() {
      _pos = localPos;
      _text = '$label: ${_formatNumber(value)}';
      _visible = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final entries = widget.values.map((v) => RadarEntry(value: v)).toList();
    final dataSets = [
      RadarDataSet(
        dataEntries: entries,
        borderColor: widget.color,
        borderWidth: 2,
        fillColor: widget.color.withOpacity(0.25),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        final maxH = constraints.maxHeight;

        // límites del tooltip
        final left = _pos == null ? 0.0 : (_pos!.dx + 10).clamp(8.0, maxW - 8.0);
        final top  = _pos == null ? 0.0 : (_pos!.dy - 10).clamp(8.0, maxH - 8.0);

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanDown: (d) => _handleDownOrMove(d.localPosition, Size(maxW, maxH)),
          onPanUpdate: (d) => _handleDownOrMove(d.localPosition, Size(maxW, maxH)),
          onPanEnd: (_) => setState(() => _visible = false),
          onTapDown: (d) => _handleDownOrMove(d.localPosition, Size(maxW, maxH)),
          onTapUp: (_) => setState(() => _visible = false),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Radar base
              RadarChart(
                RadarChartData(
                  dataSets: dataSets,
                  radarBackgroundColor: Colors.transparent,
                  borderData: FlBorderData(show: false),

                  // Títulos (los textos alrededor del radar) en BLANCO y con "label: valor"
                  titleTextStyle: const TextStyle(fontSize: 11, color: Colors.white),
                  getTitle: (index, angle) {
                    final label = (index >= 0 && index < widget.labels.length)
                        ? widget.labels[index]
                        : '$index';
                    final valueText = (index >= 0 && index < widget.values.length)
                        ? _formatNumber(widget.values[index])
                        : '';
                    return RadarChartTitle(text: '$label: $valueText');
                  },

                  // Grilla/blancos suaves
                  tickCount: 4,
                  gridBorderData: BorderSide(color: Colors.white.withOpacity(0.25)),
                ),
              ),

              // Tooltip overlay custom
              if (_visible && _pos != null && _text != null)
                Positioned(
                  left: left,
                  top: top,
                  child: _TooltipBubble(text: _text!),
                ),
            ],
          ),
        );
      },
    );
  }

  static String _formatNumber(double v) {
    if (v == v.roundToDouble()) return v.toStringAsFixed(0);
    return v.toStringAsFixed(2);
  }
}
extension<T> on List<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
