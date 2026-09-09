import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:verb_master/core/theme/app_theme.dart';
import 'package:verb_master/core/widgets/common.dart';
import 'package:verb_master/models/app_user.dart';
import 'package:verb_master/providers/dashboard_provider.dart';
import 'package:verb_master/providers/profile_provider.dart';
import 'package:verb_master/screens/auth/profile_setup_screen.dart';
import 'package:verb_master/screens/auth/login_screen.dart';
import 'package:verb_master/screens/stats/stats_screen.dart';
import 'package:verb_master/screens/tutorial/tutorial_screen.dart';
import 'package:verb_master/services/auth_service.dart';

/// Pantalla de configuración de [NOMBRE_DE_LA_APP].
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentUserProvider).value;

    return AppBackground(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Text('⚙️ Configuración',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 20),
            _SectionCard(
              title: 'Cuenta',
              children: [
                _SettingsTile(
                  icon: Icons.manage_accounts,
                  label: 'Editar perfil',
                  subtitle: _profileSummary(profile),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            const ProfileSetupScreen(firstLaunch: false),
                      ),
                    );
                  },
                ),
                _SettingsTile(
                  icon: Icons.alt_route,
                  label: 'Cambiar contraseña',
                  subtitle: 'Actualiza tu contraseña',
                  onTap: () => _changePassword(context, ref),
                ),
                _SettingsTile(
                  icon: Icons.mail_outline,
                  label: 'Correo',
                  subtitle: profile?.email ?? '',
                  onTap: null,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _SectionCard(
              title: 'Progreso',
              children: [
                _SettingsTile(
                  icon: Icons.bar_chart,
                  label: 'Estadísticas',
                  subtitle: 'Tu rendimiento y avance',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const StatsScreen()),
                    );
                  },
                ),
                _SettingsTile(
                  icon: Icons.school,
                  label: 'Verbos dominados',
                  subtitle: _progressSummary(ref),
                  onTap: null,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _SectionCard(
              title: 'Aplicación',
              children: [
                _SettingsTile(
                  icon: Icons.replay,
                  label: 'Volver a hacer el tutorial',
                  subtitle: 'Repetir la introducción',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const TutorialScreen(firstLaunch: false),
                      ),
                    );
                  },
                ),
                _SettingsTile(
                  icon: Icons.restore,
                  label: 'Reiniciar progreso',
                  subtitle: 'Borra todo tu avance (irreversible)',
                  danger: true,
                  onTap: () => _resetProgress(context, ref),
                ),
                _SettingsTile(
                  icon: Icons.logout,
                  label: 'Cerrar sesión',
                  subtitle: 'Salir de tu cuenta',
                  danger: true,
                  onTap: () => _logout(context, ref),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _SectionCard(
              title: 'Acerca de',
              children: [
                const Padding(
                  padding: EdgeInsets.only(bottom: 6),
                  child: Text(
                    'Verbally · Aprende inglés jugando',
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 13),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text(
                    'Desarrollada por ©DeAngelYt',
                    style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 14),
                  ),
                ),
                _SettingsTile(
                  icon: Icons.photo_camera,
                  label: 'Instagram',
                  subtitle: '@deangelyt',
                  leadingImage: 'assets/icon-instagram.png',
                  onTap: () => _launch(
                      context, 'https://www.instagram.com/deangelyt/'),
                ),
                _SettingsTile(
                  icon: Icons.play_circle_fill,
                  label: 'YouTube',
                  subtitle: '@TutGamingYt',
                  leadingImage: 'assets/icon-youtube.png',
                  onTap: () => _launch(
                      context, 'https://www.youtube.com/@TutGamingYt'),
                ),
                _SettingsTile(
                  icon: Icons.music_note,
                  label: 'TikTok',
                  subtitle: '@tutgamingyt',
                  leadingImage: 'assets/icon-tiktok.png',
                  onTap: () =>
                      _launch(context, 'https://www.tiktok.com/@tutgamingyt'),
                ),
                const Divider(height: 20, color: AppColors.border),
                _SettingsTile(
                  icon: Icons.support_agent,
                  label: 'Contacto / Reportar un bug',
                  subtitle: 'Escríbenos por WhatsApp',
                  onTap: () => _launchWhatsApp(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                'Verbally · Aprende inglés jugando',
                style:
                    const TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _progressSummary(WidgetRef ref) {
    final data = ref.watch(dashboardProvider).value;
    if (data == null) return 'Cargando...';
    return '${data.masteredVerbs} / ${data.totalVerbs} verbos';
  }

  /// Muestra la información que el usuario tiene registrada en su perfil,
  /// para que pueda verificar si es correcta antes de editarla.
  String _profileSummary(AppUser? profile) {
    if (profile == null) return 'Cargando...';
    final parts = <String>[profile.name];
    if (profile.birthDate != null && profile.birthDate!.isNotEmpty) {
      final d = DateTime.tryParse(profile.birthDate!);
      parts.add(d != null ? '${d.day}/${d.month}/${d.year}' : '${profile.birthDate}');
    }
    if (profile.country != null && profile.country!.isNotEmpty) {
      parts.add(profile.country!);
    }
    return parts.join(' · ');
  }

  Future<void> _changePassword(BuildContext context, WidgetRef ref) async {
    // Solicita al usuario su correo y envía un email de recuperación.
    final email = ref.read(currentUserProvider).value?.email ?? '';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundLight,
        title: const Text('Cambiar contraseña'),
        content: Text(
            'Enviaremos un correo de recuperación a $email para que puedas'
            ' establecer una nueva contraseña. ¿Continuar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Enviar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      final auth = ref.read(authServiceProvider);
      await auth.sendPasswordReset(email);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Te hemos enviado un correo para restablecer tu contraseña.')));
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content:
                Text('No pudimos enviar el correo. Comprueba tu conexión.')));
      }
    }
  }

  Future<void> _resetProgress(BuildContext context, WidgetRef ref) async {
    // Paso 1: aviso claro de que es irreversible.
    final warned = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundLight,
        title: const Text('¿Reiniciar todo tu progreso?'),
        content: const Text(
            'Se borrará todo tu avance: verbos dominados, XP, niveles, logros '
            'y rachas. Para confirmar tendrás que escribir tu contraseña. '
            'Esta acción NO se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Continuar'),
          ),
        ],
      ),
    );
    if (warned != true) return;

    // Paso 2: pedir la contraseña para confirmar la identidad.
    final email = ref.read(currentUserProvider).value?.email ?? '';
    final password = await _askPassword(context, email);
    if (password == null) return;

    // Paso 3: reiniciar.
    final messenger = ScaffoldMessenger.of(context);
    try {
      final auth = ref.read(authServiceProvider);
      await auth.signInWithEmail(email, password);
      final uid = auth.userId!;
      await ref.read(databaseServiceProvider).resetProgress(uid);
      ref.invalidate(dashboardProvider);
      await ref.read(currentUserProvider.notifier).refresh();
      if (context.mounted) {
        messenger.showSnackBar(
            const SnackBar(content: Text('Tu progreso se ha reiniciado.')));
      }
    } catch (e) {
      if (context.mounted) {
        messenger.showSnackBar(SnackBar(
            content: Text(e.toString().contains('incorrectos')
                ? 'Contraseña incorrecta. No se reinició nada.'
                : 'No pudimos reiniciar tu progreso. Inténtalo de nuevo.')));
      }
    }
  }

  Future<void> _launch(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('No pudimos abrir el enlace.')));
    }
  }

  Future<void> _launchWhatsApp(BuildContext context) async {
    final uri = Uri.parse(
        'https://wa.me/573144924754?text=${Uri.encodeComponent('Hola, les escribo desde la app Verbally para reportar un problema o sugerencia.')}');
    await _launch(context, uri.toString());
  }

  Future<String?> _askPassword(BuildContext context, String email) {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundLight,
        title: const Text('Confirma tu contraseña'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Para tu cuenta: $email',
                style:
                    const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              obscureText: true,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Contraseña',
                hintText: 'Escribe tu contraseña',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Reiniciar'),
          ),
        ],
      ),
    );
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundLight,
        title: const Text('¿Cerrar sesión?'),
        content: const Text('Volverás a la pantalla de inicio de sesión.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(authServiceProvider).signOut();
    ref.invalidate(currentUserProvider);
    if (context.mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _SectionCard({required this.title, required this.children});
  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback? onTap;
  final bool danger;
  final String? leadingImage;
  const _SettingsTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    this.onTap,
    this.danger = false,
    this.leadingImage,
  });

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.error : null;
    final Widget leading = leadingImage != null
        ? SizedBox(
            width: 24,
            height: 24,
            child: Image.asset(
              leadingImage!,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) =>
                  Icon(icon, color: color ?? AppColors.primary),
            ),
          )
        : Icon(icon, color: color ?? AppColors.primary);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: leading,
      title: Text(label,
          style: TextStyle(
              color: color ?? AppColors.textPrimary,
              fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
      trailing: onTap != null
          ? const Icon(Icons.chevron_right, color: AppColors.textSecondary)
          : null,
      onTap: onTap,
    );
  }
}
