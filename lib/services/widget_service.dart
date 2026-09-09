import 'package:home_widget/home_widget.dart';

import 'package:verb_master/core/utils/level_system.dart';
import 'package:verb_master/models/app_user.dart';
import 'package:verb_master/providers/dashboard_provider.dart';

/// Sincroniza los datos del jugador con los widgets del launcher de Android.
///
/// Cada widget (racha, XP/rango, nivel, estadísticas y top 5) lee los valores
/// que aquí guardamos y que la parte nativa (HomeWidgetProvider) renderiza.
class WidgetService {
  WidgetService._();
  static final WidgetService instance = WidgetService._();

  static const String _widgetRacha = 'WidgetRachaProvider';
  static const String _widgetXp = 'WidgetXpProvider';
  static const String _widgetNivel = 'WidgetNivelProvider';
  static const String _widgetStats = 'WidgetStatsProvider';
  static const String _widgetTop5 = 'WidgetTop5Provider';

  /// Llama al receptor nativo para que re-renderice todos los widgets.
  Future<void> _renderAll() async {
    await HomeWidget.updateWidget(name: _widgetRacha);
    await HomeWidget.updateWidget(name: _widgetXp);
    await HomeWidget.updateWidget(name: _widgetNivel);
    await HomeWidget.updateWidget(name: _widgetStats);
    await HomeWidget.updateWidget(name: _widgetTop5);
  }

  /// Guarda los datos del usuario en las preferencias nativas y actualiza todos
  /// los widgets. Se llama al abrir la app, tras jugar y al configurar el perfil.
  Future<void> updateWidgets({
    required AppUser user,
    required DashboardData data,
    List<Map<String, dynamic>> leaderboard = const [],
  }) async {
    final rank = LevelSystem.levelForXp(user.xp);
    final overall = data.overallPercentage.round();
    final unlockedLogros =
        data.achievements.where((a) => a.unlocked).length;

    await HomeWidget.saveWidgetData<String>('name', user.name);
    await HomeWidget.saveWidgetData<int>('xp', user.xp);
    await HomeWidget.saveWidgetData<int>('rango', rank);
    await HomeWidget.saveWidgetData<int>('streak', data.streak);
    await HomeWidget.saveWidgetData<int>('masteredVerbs', data.masteredVerbs);
    await HomeWidget.saveWidgetData<int>('totalVerbs', data.totalVerbs);
    await HomeWidget.saveWidgetData<int>('nivel', data.currentLevelNumber);
    await HomeWidget.saveWidgetData<int>('logros', unlockedLogros);
    await HomeWidget.saveWidgetData<int>('overall', overall);

    // Top 5 del ranking.
    final topNames = leaderboard
        .take(5)
        .map((e) => e['name']?.toString() ?? 'Jugador')
        .toList();
    while (topNames.length < 5) {
      topNames.add('—');
    }
    for (var i = 0; i < topNames.length; i++) {
      await HomeWidget.saveWidgetData<String>('top$i', topNames[i]);
    }

    await _renderAll();
  }
}