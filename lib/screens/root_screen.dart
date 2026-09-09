import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:verb_master/providers/profile_provider.dart';
import 'package:verb_master/screens/auth/login_screen.dart';
import 'package:verb_master/screens/auth/profile_setup_screen.dart';
import 'package:verb_master/screens/home/main_shell.dart';
import 'package:verb_master/screens/splash/splash_screen.dart';
import 'package:verb_master/screens/tutorial/tutorial_screen.dart';
import 'package:verb_master/services/auth_service.dart';

/// Orquesta el flujo inicial: Splash → Login → Tutorial → Home.
class RootScreen extends ConsumerStatefulWidget {
  const RootScreen({super.key});

  @override
  ConsumerState<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends ConsumerState<RootScreen> {
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    // Tope de seguridad por si la autenticación tarda: nunca más de 1.6s.
    // El splash también se cierra antes si el estado ya es conocido.
    Timer(const Duration(milliseconds: 1600), () {
      if (mounted && _showSplash) setState(() => _showSplash = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final authStatus = ref.watch(authStatusProvider);

    // Saltamos el splash ni bien conocemos el estado de la sesión.
    if (_showSplash && authStatus != AuthStatus.unknown) {
      if (mounted) Future.microtask(() {
        if (mounted) setState(() => _showSplash = false);
      });
    }
    if (_showSplash) return const SplashScreen();

    if (authStatus == AuthStatus.unknown ||
        authStatus == AuthStatus.signedOut) {
      return const LoginScreen();
    }

    // Sesión iniciada: cargamos perfil para decidir tutorial vs home.
    final profile = ref.watch(currentUserProvider);
    return profile.when(
      loading: () => const _LoadingScaffold(),
      error: (err, st) => _ErrorScaffold(
        message: 'No pudimos cargar tu progreso. Comprueba tu conexión e inténtalo nuevamente.',
        technical: err.toString(),
        onRetry: () => ref.invalidate(currentUserProvider),
      ),
      data: (user) {
        if (user == null) return const LoginScreen();
        // Si el nombre está vacío (primer registro manual/Google), completar perfil.
        if (user.name.trim().isEmpty) {
          return const ProfileSetupScreen(firstLaunch: true);
        }
        // Tutorial automático solo si no está completado.
        if (!user.tutorialCompleted) {
          return const TutorialScreen(firstLaunch: true);
        }
        return const MainShell();
      },
    );
  }
}

class _LoadingScaffold extends StatelessWidget {
  const _LoadingScaffold();
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}

class _ErrorScaffold extends StatelessWidget {
  final String message;
  final String? technical;
  final VoidCallback onRetry;
  const _ErrorScaffold(
      {required this.message, this.technical, required this.onRetry});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 60, color: Colors.grey),
              const SizedBox(height: 16),
              Text(message, textAlign: TextAlign.center),
              if (technical != null) ...[
                const SizedBox(height: 8),
                SelectableText(
                  technical!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 11,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onRetry,
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
