import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

void showAppSnackBar(BuildContext context, String message, {bool isError = false}) {
  final p = context.ps;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(color: p.card)),
        backgroundColor: isError ? p.danger : p.text,
        duration: const Duration(seconds: 2),
      ),
    );
}

/// Encabezado de onboarding con texto de paso, porcentaje y barra verde.
class StepProgressHeader extends StatelessWidget {
  final String stepText;
  final double progress;

  const StepProgressHeader({super.key, required this.stepText, required this.progress});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              stepText,
              style: const TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.w600, fontSize: 13),
            ),
            Text('${(progress * 100).toInt()}%', style: const TextStyle(color: AppColors.textGrey, fontSize: 13)),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ClipRRect(
          borderRadius: const BorderRadius.all(Radius.circular(10)),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: AppColors.progressBg,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryGreen),
          ),
        ),
      ],
    );
  }
}

/// Círculo menta con ícono verde, usado como cabecera visual de las pantallas.
class IconBadge extends StatelessWidget {
  final IconData icon;
  final double size;
  final double iconSize;

  const IconBadge({super.key, required this.icon, this.size = 68, this.iconSize = 30});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppGradients.badge,
      ),
      child: Icon(icon, color: AppGradients.on, size: iconSize),
    );
  }
}

/// Tarjeta hero con el degradado vidrio esmeralda.
class GlassHeroCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;

  const GlassHeroCard({
    super.key,
    required this.child,
    this.padding = AppSpacing.featuredPadding,
    this.borderRadius = AppRadius.featuredRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: AppGradients.glow,
        border: Border.all(color: Colors.white.withValues(alpha: 0.34), width: 1.15),
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Stack(
          children: [
            const Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: AppGradients.hero))),
            const Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: AppGradients.sheen))),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }
}

/// Título de sección con ícono a la izquierda y widget opcional a la derecha.
class SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;

  const SectionHeader({super.key, required this.icon, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    return Row(
      children: [
        Icon(icon, size: 18, color: p.accent),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(title, style: AppTextStyles.sectionTitle.copyWith(color: p.text))),
        ?trailing,
      ],
    );
  }
}

/// Botón primario de ancho fijo (300) con ícono final opcional.
class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;

  const PrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon = Icons.arrow_forward,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    return SizedBox(
      width: AppSpacing.maxButtonWidth,
      height: AppSpacing.buttonHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: AppRadius.buttonRadius,
          gradient: enabled ? AppGradients.button : null,
          color: enabled ? null : context.ps.hairline,
          boxShadow: enabled ? AppGradients.glow : null,
          border: Border.all(color: Colors.white.withValues(alpha: enabled ? 0.28 : 0.08), width: 1),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? onPressed : null,
            borderRadius: AppRadius.buttonRadius,
            splashColor: Colors.white.withValues(alpha: 0.16),
            child: Center(
              child: isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            text,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppGradients.on,
                            ),
                          ),
                        ),
                        if (icon != null) ...[
                          const SizedBox(width: AppSpacing.sm),
                          Icon(icon, size: 20, color: AppGradients.on),
                        ],
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// CTA de ancho completo con el degradado vidrio.
class GradientActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final IconAlignment iconAlignment;
  final double height;

  const GradientActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconAlignment = IconAlignment.start,
    this.height = 46,
  });

  @override
  Widget build(BuildContext context) {
    final iconWidget = icon == null ? null : Icon(icon, size: 18, color: AppGradients.on);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadius.buttonRadius,
        gradient: AppGradients.button,
        boxShadow: AppGradients.glow,
        border: Border.all(color: Colors.white.withValues(alpha: 0.28), width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: AppRadius.buttonRadius,
          splashColor: Colors.white.withValues(alpha: 0.16),
          child: SizedBox(
            height: height,
            width: double.infinity,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (iconWidget != null && iconAlignment == IconAlignment.start) ...[
                  iconWidget,
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: AppGradients.on),
                  ),
                ),
                if (iconWidget != null && iconAlignment == IconAlignment.end) ...[
                  const SizedBox(width: 8),
                  iconWidget,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Barra inferior fija con fondo suave que aloja uno o más botones centrados.
class BottomActionBar extends StatelessWidget {
  final List<Widget> children;

  const BottomActionBar({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.footerBg,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.md),
                children[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Fila informativa con ícono pequeño y texto gris.
class InfoNote extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color iconColor;

  const InfoNote({
    super.key,
    required this.text,
    this.icon = Icons.info_outline,
    this.iconColor = AppColors.textGrey,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: iconColor),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(text, style: const TextStyle(fontSize: 12.5, color: AppColors.textGrey, height: 1.3)),
        ),
      ],
    );
  }
}

/// AppBar estándar de pantallas secundarias, con línea divisoria inferior.
class AppSubpageBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  const AppSubpageBar({super.key, required this.title});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 1);

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    return AppBar(
      leading: IconButton(
        icon: Icon(Icons.arrow_back, color: p.text),
        onPressed: () => Navigator.maybePop(context),
      ),
      title: Text(title),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(color: p.hairline, height: 1),
      ),
    );
  }
}
