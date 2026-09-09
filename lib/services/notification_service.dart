import 'dart:ui' show Color;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Gestiona las notificaciones locales que incentivan al usuario a volver
/// a jugar cuando lleva tiempo sin entrar.
///
/// Diseño con el estilo de la app: color primario (morado), icono de la app
/// y mensajes motivacionales aleatorios épicos en español.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  /// Mensajes épicos que invitan a volver a jugar.
  static const List<({String title, String body})> _messages = [
    (
      title: '¡Te extrañamos, campeón! 🏆',
      body:
          'Tu racha está en juego. Entra a jugar y sigue subiendo de rango. ¡Faltan XP por ganar!'
    ),
    (
      title: 'El ranking no espera 👑',
      body:
          'Otros jugadores ya sumaron XP hoy. Toma tu turno y sube en el Top global.'
    ),
    (
      title: 'Un nivel te está esperando 🚀',
      body:
          'Nuevos verbos te esperan. Domínalos al 80% y desbloquea el siguiente nivel.'
    ),
    (
      title: 'Tu cerebro quiere inglés 🧠',
      body:
          '5 minutos de quiz hoy = progreso para siempre. ¡Entra y ponte a prueba!'
    ),
    (
      title: 'No rompas la racha 🔥',
      body:
          'Estudiar 10 minutos al día es la clave. Vuelve y mantén tu constancia.'
    ),
    (
      title: 'Hay 100 logros por conquistar ⭐',
      body:
          'Cada sesión suma. Entra, gana XP y desbloquea tu próximo trofeo.'
    ),
  ];

  /// Inicializa el plugin y configura el diseño de las notificaciones.
  Future<void> init() async {
    if (_initialized) return;

    tz.initializeTimeZones();

    const androidInit = AndroidInitializationSettings(
      // Icono de la app para la notificación.
      '@mipmap/ic_launcher',
    );
    const darwinInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const settings =
        InitializationSettings(android: androidInit, iOS: darwinInit);

    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (_) {},
      onDidReceiveBackgroundNotificationResponse: (_) {},
    );

    _initialized = true;
  }

  /// Solicita el permiso de notificaciones (Android 13+ lo pide en runtime).
  Future<void> requestPermission() async {
    await init();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      final granted = await android.requestNotificationsPermission();
      // Si no se otorgó el permiso exacto, no forzamos; el usuario decide.
      if (granted == false) {
        // No lanzamos error: la app funciona igual sin notificaciones.
      }
      await android.requestExactAlarmsPermission();
    }
  }

  /// Programa un recordatorio para [whenDate] (por defecto en ~2h) si el
  /// usuario no vuelve a jugar. Se usa un estilo acorde a la app.
  ///
  /// El recordatorio se cancela si el usuario entra a la app antes de [whenDate]
  /// (llamando a [cancelReminder] desde [scheduleNextReminder]).
  Future<void> scheduleReminderIfInactive({
    DateTime? at,
  }) async {
    await init();
    final when = at ?? DateTime.now().add(const Duration(hours: 2));
    final msg = _messages[_randomInt(_messages.length)];

    const androidDetails = AndroidNotificationDetails(
      'verbally_reminder',
      'Recordatorios de Verbally',
      channelDescription:
          'Avisos para que vuelvas a jugar y sigas aprendiendo inglés.',
      importance: Importance.high,
      priority: Priority.high,
      color: Color(0xFF6C4DF6),
      colorized: true,
      category: AndroidNotificationCategory.reminder,
      visibility: NotificationVisibility.public,
      playSound: true,
      enableVibration: true,
    );
    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentSound: true,
      presentBadge: true,
    );
    const details = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
    );

    await _plugin.zonedSchedule(
      _reminderId,
      msg.title,
      msg.body,
      tz.TZDateTime.from(when, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: 'verbally_reminder',
    );
  }

  /// Cancela el recordatorio pendiente (ej. al entrar a la app).
  Future<void> cancelReminder() async {
    await init();
    await _plugin.cancel(_reminderId);
  }

  /// Cancela y reprograma el recordatorio (se llama al abrir la app o tras una
  /// sesión de juego).
  Future<void> rescheduleReminder() async {
    await init();
    await cancelReminder();
    await scheduleReminderIfInactive();
  }

  int _randomInt(int max) => DateTime.now().millisecondsSinceEpoch % max;

  static const int _reminderId = 747001;
}