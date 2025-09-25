import 'package:flutter/material.dart';
import 'package:sig_proyecto/components/utils/sidebar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<FeatureCard> features = [
    FeatureCard(
      icon: Icons.insert_chart_outlined,
      title: 'Gráficas Interactivas',
      description: 'Visualiza tus datos con gráficos dinámicos e interactivos',
      color: Colors.green,
    ),
    FeatureCard(
      icon: Icons.description_outlined,
      title: 'Reportes Detallados',
      description: 'Genera reportes completos con insights y recomendaciones',
      color: Colors.orange,
    ),
    FeatureCard(
      icon: Icons.auto_graph,
      title: 'Tendencias en Tiempo Real',
      description: 'Monitorea cambios y patrones en tus datos actualizados',
      color: Colors.teal,
    ),
    FeatureCard(
      icon: Icons.insights,
      title: 'Insights Automáticos',
      description: 'Descubre patrones ocultos con inteligencia artificial',
      color: Colors.red,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const SideBar(),
      appBar: AppBar(
        title: const Text('Bienvenido'),
        foregroundColor: Colors.white,
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue.shade600, Colors.purple.shade600],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue.shade50,
              Colors.white,
              Colors.purple.shade50,
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.blue.shade600, Colors.purple.shade600],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.analytics,
                      size: 80,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Plataforma de Análisis de Datos',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      'Transforma tus datos en insights valiosos con nuestra suite completa de herramientas de análisis',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white.withOpacity(0.9),
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 40),

              // Section Title
              const Text(
                'Características Principales',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Descubre todo lo que puedes hacer con nuestra plataforma',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),
              ),
              
              const SizedBox(height: 30),

              // Features Grid
              LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;

                  // columnas responsivas
                  int crossAxisCount;
                  if (width < 600) {
                    crossAxisCount = 1;        // móvil
                  } else if (width < 1000) {
                    crossAxisCount = 2;        // tablet chica
                  } else {
                    crossAxisCount = 3;        // pantallas grandes
                  }

                  // calculamos un alto objetivo por tarjeta (ajusta a gusto)
                  // childAspectRatio = widthItem / heightItem
                  final spacing = 16.0;
                  final cardWidth =
                      (width - (crossAxisCount - 1) * spacing) / crossAxisCount;
                  final targetCardHeight = 220.0; // dale más altura si lo necesitas
                  final aspect = cardWidth / targetCardHeight;

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: spacing,
                      mainAxisSpacing: spacing,
                      childAspectRatio: aspect,
                    ),
                    itemCount: features.length,
                    itemBuilder: (context, index) => _buildFeatureCard(features[index]),
                  );
                },
              ),

              const SizedBox(height: 40),

              // CTA Section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.rocket_launch,
                      size: 50,
                      color: Colors.blue.shade600,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      '¿Listo para comenzar?',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Sube tu primer dataset en la web y comienza a explorar el poder del análisis de datos',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 20),
                    
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureCard(FeatureCard feature) {
    return Card(
      elevation: 8,
      clipBehavior: Clip.antiAlias, // evita desbordes visuales
      shadowColor: feature.color.withOpacity(0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, feature.color.withOpacity(0.05)],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min, // <-- no fuerces más alto de lo necesario
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: feature.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(feature.icon, size: 40, color: feature.color),
            ),
            const SizedBox(height: 12),
            Text(
              feature.title,
              textAlign: TextAlign.center,
              maxLines: 2, // <-- evita desborde
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            // Flexible para que el párrafo se adapte a la altura disponible
            Flexible(
              child: Text(
                feature.description,
                textAlign: TextAlign.center,
                softWrap: true,
                maxLines: 3, // <-- limita líneas
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

}

class FeatureCard {
  final IconData icon;
  final String title;
  final String description;
  final Color color;

  FeatureCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });
}