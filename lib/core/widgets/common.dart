import 'dart:math';
import 'package:flutter/material.dart';
import 'package:verb_master/core/theme/app_theme.dart';

/// Fondo con gradientes y orbes de luz de aspecto futurista.
class AppBackground extends StatelessWidget {
  final Widget child;
  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF141633), Color(0xFF0F1024), Color(0xFF0B0B1E)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -80,
            right: -60,
            child: _GlowOrb(
              size: 220,
              color: AppColors.primary.withOpacity(0.25),
            ),
          ),
          Positioned(
            top: 200,
            left: -80,
            child: _GlowOrb(
              size: 200,
              color: AppColors.secondary.withOpacity(0.15),
            ),
          ),
          Positioned(
            bottom: -60,
            right: -40,
            child: _GlowOrb(
              size: 180,
              color: AppColors.accent.withOpacity(0.12),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  final double size;
  final Color color;
  const _GlowOrb({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withOpacity(0)]),
      ),
    );
  }
}

/// Tarjeta redondeada con sombra suave.
class GlassCard extends StatelessWidget {
  final Widget? child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final VoidCallback? onTap;
  final BorderRadius? borderRadius;

  const GlassCard({
    super.key,
    this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.color,
    this.onTap,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color ?? AppColors.card.withOpacity(0.9),
            (color ?? AppColors.card).withOpacity(0.7),
          ],
        ),
        borderRadius: borderRadius ?? BorderRadius.circular(20),
        border: Border.all(color: AppColors.border.withOpacity(0.6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: onTap != null
          ? InkWell(
              onTap: onTap,
              borderRadius: borderRadius ?? BorderRadius.circular(20),
              child: child,
            )
          : child,
    );
  }
}

/// Barra de progreso redondeada (sin animación propia para máximo rendimiento).
class AppProgressBar extends StatelessWidget {
  final double value; // 0-1
  final Color? color;
  final double height;
  const AppProgressBar({
    super.key,
    required this.value,
    this.color,
    this.height = 10,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        minHeight: height,
        backgroundColor: AppColors.border.withValues(alpha: 0.4),
        valueColor: AlwaysStoppedAnimation(
          color ?? AppColors.primaryGradient.colors.first,
        ),
      ),
    );
  }
}

/// Botón con gradiente de aspecto moderno.
class GradientButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final LinearGradient? gradient;
  final bool expand;
  final Widget? child;

  const GradientButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.gradient,
    this.expand = true,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: expand ? double.infinity : null,
      decoration: BoxDecoration(
        gradient: gradient ?? AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: (gradient ?? AppColors.primaryGradient).colors.first
                .withValues(alpha: 0.4),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onPressed,
          // Asegura que el área completa capte el clic, importante en web/desktop.
          customBorder: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: MouseRegion(
            cursor: onPressed == null
                ? SystemMouseCursors.basic
                : SystemMouseCursors.click,
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: child ??
                  Row(
                    mainAxisSize:
                        expand ? MainAxisSize.max : MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, color: Colors.white),
                        const SizedBox(width: 10),
                      ],
                      Flexible(
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Avatar circular con imagen o iniciales.
class UserAvatar extends StatelessWidget {
  final String? url;
  final String name;
  final double size;
  const UserAvatar({
    super.key,
    this.url,
    required this.name,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    Widget content;
    if (url != null && url!.isNotEmpty) {
      content = ClipOval(
        child: Image.network(
          url!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _initialsCircle(initial),
        ),
      );
    } else {
      content = _initialsCircle(initial);
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primary, width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.4),
            blurRadius: 12,
          ),
        ],
      ),
      child: content,
    );
  }

  Widget _initialsCircle(String initial) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.primaryGradient,
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.45,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// Skeleton shimmer para estados de carga.
class ShimmerBox extends StatelessWidget {
  final double width;
  final double height;
  final BorderRadius radius;
  const ShimmerBox({
    super.key,
    this.width = double.infinity,
    this.height = 20,
    this.radius = const BorderRadius.all(Radius.circular(12)),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.cardLight,
        borderRadius: radius,
      ),
    );
  }
}

/// Genera un índice "aleatorio" estable a partir de un string (para gradientes).
int stableIndex(String seed, int modulo) {
  final r = Random(seed.hashCode);
  return r.nextInt(modulo);
}
