import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sig_proyecto/models/dataset.dart';
import 'package:sig_proyecto/screens/datasets/datasetGraficos.dart';
import 'package:sig_proyecto/services/api/datasetService.dart';

class DatasetView extends StatefulWidget {
  const DatasetView({Key? key}) : super(key: key);

  @override
  _DatasetViewState createState() => _DatasetViewState();
}

class _DatasetViewState extends State<DatasetView> with TickerProviderStateMixin {
  late DatasetService datasetService;
  late AnimationController _anim;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    datasetService = DatasetService();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeInOut);
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      await datasetService.loadDatasets();
      if (mounted) _anim.forward();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cargar datasets: $e')),
      );
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<DatasetService>.value(
      value: datasetService,
      child: Consumer<DatasetService>(
        builder: (context, service, child) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Lista de Datasets'),
              foregroundColor: Colors.white,
              elevation: 0,
              backgroundColor: Colors.transparent,
              flexibleSpace: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.blue.shade900,
                      Colors.blue.shade700,
                      Colors.purple.shade600,
                      Colors.purple.shade800,
                    ],
                    stops: const [0.0, 0.3, 0.7, 1.0],
                  ),
                ),
              ),
            ),
            body: Container(
              decoration: BoxDecoration(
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
              ),
              child: SafeArea(
                child: RefreshIndicator(
                  color: Colors.white,
                  backgroundColor: Colors.blueGrey.shade700,
                  onRefresh: _loadData,
                  child: service.isLoading
                      ? const _LoadingState()
                      : service.datasets.isEmpty
                          ? const _EmptyState()
                          : FadeTransition(
                              opacity: _fade,
                              child: ListView.builder(
                                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                                itemCount: service.datasets.length,
                                itemBuilder: (context, index) {
                                  final Dataset ds = service.datasets[index];
                                  return _DatasetGlassCard(
                                    index: index,
                                    dataset: ds,
                                    onOpen: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => DatasetGraficos(dataSourceId: ds.id),
                                        ),
                                      );
                                    },
                                    onDelete: () {
                                      // Aquí puedes implementar delete si lo necesitas
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Acción de eliminar pendiente')),
                                      );
                                    },
                                  );
                                },
                              ),
                            ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Estado de carga con shimmer simple
class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: 6,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        return _GlassSkeleton();
      },
    );
  }
}

/// Estado vacío con estilo del login
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.dataset_outlined, size: 72, color: Colors.white.withOpacity(0.9)),
            const SizedBox(height: 16),
            const Text(
              'No hay datasets disponibles',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              'Sube tu primer dataset desde la web para comenzar a explorar.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withOpacity(0.85)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Card con glassmorphism + blur y acciones
class _DatasetGlassCard extends StatelessWidget {
  final int index;
  final Dataset dataset;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  const _DatasetGlassCard({
    Key? key,
    required this.index,
    required this.dataset,
    required this.onOpen,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, (1 - value) * 16),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withOpacity(0.28), width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.25),
                  blurRadius: 18,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Icono/Avatar
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.18),
                    border: Border.all(color: Colors.white.withOpacity(0.28), width: 1.2),
                  ),
                  child: const Icon(Icons.table_chart_outlined, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 14),

                // Texto
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _twoLineText(
                        title: dataset.name.isEmpty ? 'Sin nombre' : dataset.name,
                        subtitle: 'Schema: ${dataset.schema}${dataset.table != null && dataset.table!.isNotEmpty ? "  ·  Tabla: ${dataset.table}" : ""}',
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 14, color: Colors.white70),
                          const SizedBox(width: 6),
                          Text(
                            _formatDate(dataset.createdAt),
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Acciones
                const SizedBox(width: 10),
                _GlassIconButton(
                  icon: Icons.play_arrow_rounded,
                  color: Colors.greenAccent,
                  tooltip: 'Ver gráficos',
                  onTap: onOpen,
                ),
                const SizedBox(width: 8),
                _GlassIconButton(
                  icon: Icons.delete_outline_rounded,
                  color: Colors.redAccent,
                  tooltip: 'Eliminar',
                  onTap: onDelete,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Widget _twoLineText({required String title, required String subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.white70, fontSize: 12.5, height: 1.2),
        ),
      ],
    );
  }

static String _formatDate(DateTime? date) {
  if (date == null) return '—';

  // Lo convertimos a un formato legible, ej: "2025-09-25 · 14:30"
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');

  return "$year-$month-$day · $hour:$minute";
}

}

/// Botón con glass para acciones
class _GlassIconButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;

  const _GlassIconButton({
    Key? key,
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bg = Colors.white.withOpacity(0.14);
    final border = Colors.white.withOpacity(0.28);

    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: border, width: 1.2),
          ),
          child: Icon(icon, color: color, size: 26),
        ),
      ),
    );
  }
}

/// Skeleton de tarjeta estilo glass para el loading
class _GlassSkeleton extends StatelessWidget {
  const _GlassSkeleton();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          height: 86,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.10),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withOpacity(0.22), width: 1.0),
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.14),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _shimmerBar(width: 180),
                    const SizedBox(height: 8),
                    _shimmerBar(width: 240, height: 10),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              _shimmerSquare(),
              const SizedBox(width: 8),
              _shimmerSquare(),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _shimmerBar({double width = 160, double height = 12}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }

  static Widget _shimmerSquare({double size = 42}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(14),
      ),
    );
  }
}
