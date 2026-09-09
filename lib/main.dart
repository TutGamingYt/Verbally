import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:verb_master/core/theme/app_theme.dart';
import 'package:verb_master/screens/root_screen.dart';
import 'package:verb_master/services/notification_service.dart';
import 'package:verb_master/services/supabase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Solo se espera a Supabase (auth) porque es lo que decide el flujo inicial.
  // Las notificaciones se inicializan y se pide permiso EN SEGUNDO PLANO para
  // no bloquear el primer frame; cada método del servicio ya las inicializa
  // internamente cuando hace falta, así que no se pierde funcionalidad.
  await SupabaseService.init();
  unawaited(_initNotificationsInBackground());
  runApp(const ProviderScope(child: VerbMasterApp()));
}

/// Inicializa las notificaciones y pide permiso sin bloquear el arranque.
Future<void> _initNotificationsInBackground() async {
  await NotificationService.instance.init();
  NotificationService.instance.requestPermission();
}

class VerbMasterApp extends StatelessWidget {
  const VerbMasterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Verbally',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const RootScreen(),
    );
  }
}
