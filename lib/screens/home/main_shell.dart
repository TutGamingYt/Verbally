import 'package:flutter/material.dart';
import 'package:verb_master/core/theme/app_theme.dart';
import 'package:verb_master/screens/home/home_screen.dart';
import 'package:verb_master/screens/ranking/ranking_screen.dart';
import 'package:verb_master/screens/settings/settings_screen.dart';
import 'package:verb_master/services/notification_service.dart';

/// Contenedor principal con navegación inferior: Inicio, Top, Configuración.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const _tabs = [
    HomeScreen(),
    RankingScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // El usuario está activo dentro de la app: reprogramamos el recordatorio
    // para que no salte mientras está jugando y aparezca cuando lleve inactividad.
    NotificationService.instance.rescheduleReminder();
  }

  @override
  Widget build(BuildContext context) {
    // Mejoramos las transiciones entre pestañas.
    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.backgroundLight,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          child: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Inicio',
              ),
              NavigationDestination(
                icon: Icon(Icons.emoji_events_outlined),
                selectedIcon: Icon(Icons.emoji_events_rounded),
                label: 'Top',
              ),
              NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings_rounded),
                label: 'Config.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
