import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:sig_proyecto/screens/datasets/datasetView.dart';
import 'package:sig_proyecto/screens/login/home_screen.dart';
import 'package:sig_proyecto/screens/login/login_screen.dart';
import 'package:sig_proyecto/services/auth/auth_service.dart';

class SideBar extends StatelessWidget {
  const SideBar({super.key});

  LinearGradient get _bgGradient => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color.fromARGB(255, 7, 32, 70),
      Color.fromARGB(255, 11, 48, 85),
      Color.fromARGB(255, 51, 14, 61),
      Color.fromARGB(255, 54, 14, 78),
    ],
    stops: [0.0, 0.33, 0.66, 1.0],
  );

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        decoration: BoxDecoration(gradient: _bgGradient),
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              // Header con branding
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                  
                    
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Logo circular con borde sutil
                      Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
                          color: Colors.white.withOpacity(0.12),
                        ),
                        clipBehavior: Clip.hardEdge,
                        child: Image.asset(
                          'assets/utils/logo.png',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Icon(Icons.analytics_outlined, size: 48, color: Colors.white.withOpacity(0.9)),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'ANALYTICA',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'BIENVENIDO',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 12,
                          letterSpacing: 2,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Sección título
              _SectionTitle(text: 'SISTEMAS'),

              _NavItem(
                icon: Icons.storage_rounded,
                label: 'Ver datasets',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const DatasetView()),
                  );
                },
              ),

              const SizedBox(height: 16),
              _DividerLine(),

              _SectionTitle(text: 'CUENTA'),

              _NavItem(
                icon: Icons.logout_rounded,
                label: 'Cerrar sesión',
                color: Colors.redAccent,
                onTap: () {
                  Provider.of<AuthService>(context, listen: false).logut();
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (_) => false,
                  );
                },
              ),

              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.white.withOpacity(0.75),
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

class _DividerLine extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Divider(
      color: Colors.white.withOpacity(0.2),
      thickness: 1,
      height: 24,
      indent: 16,
      endIndent: 16,
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const _NavItem({
    Key? key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final baseColor = color ?? Colors.white;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Material(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          splashColor: Colors.white.withOpacity(0.08),
          highlightColor: Colors.white.withOpacity(0.04),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Icon(icon, color: baseColor.withOpacity(0.9)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: baseColor,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: baseColor.withOpacity(0.7)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
