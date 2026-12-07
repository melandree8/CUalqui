import 'package:flutter/material.dart';

import 'pin_login.dart';
import 'services/app_settings.dart';
import 'services/biometric_service.dart';
import 'theme/app_theme.dart';
import 'widgets/common_widgets.dart';

enum _ScanState { checking, idle, scanning, success, error, unavailable }

/// Vincula el sensor biométrico del teléfono al desbloqueo de PaySpeaker.
///
/// Desde el onboarding continúa hacia [PinLogin]; desde Ajustes devuelve
/// `true` con `Navigator.pop` si la huella quedó vinculada.
class RegistrarHuella extends StatefulWidget {
  final bool fromOnboarding;

  const RegistrarHuella({super.key, this.fromOnboarding = false});

  @override
  State<RegistrarHuella> createState() => _RegistrarHuellaState();
}

class _RegistrarHuellaState extends State<RegistrarHuella> with SingleTickerProviderStateMixin {
  final _biometrics = BiometricService.instance;
  late final AnimationController _animation;

  _ScanState _state = _ScanState.checking;
  String _message = '';

  @override
  void initState() {
    super.initState();
    _animation = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();
    _checkAvailability();
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  Future<void> _checkAvailability() async {
    final available = await _biometrics.isAvailable();
    if (!mounted) return;
    setState(() {
      _state = available ? _ScanState.idle : _ScanState.unavailable;
      _message = available ? '' : BiometricService.messageFor(BiometricResult.notEnrolled);
    });
  }

  Future<void> _startScan() async {
    setState(() {
      _state = _ScanState.scanning;
      _message = '';
    });

    final result = await _biometrics.authenticate(
      reason: 'Confirma tu huella para vincularla al desbloqueo de PaySpeaker',
    );
    if (!mounted) return;

    if (result == BiometricResult.success) {
      await AppSettings.instance.setBiometricEnabled(true);
      if (!mounted) return;
      setState(() => _state = _ScanState.success);
      await Future.delayed(const Duration(milliseconds: 1400));
      if (mounted) _finish(linked: true);
    } else {
      setState(() {
        _state = result == BiometricResult.notAvailable || result == BiometricResult.notEnrolled
            ? _ScanState.unavailable
            : _ScanState.error;
        _message = BiometricService.messageFor(result);
      });
    }
  }

  void _finish({required bool linked}) {
    if (widget.fromOnboarding) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const PinLogin()));
    } else {
      Navigator.pop(context, linked);
    }
  }

  String get _title {
    switch (_state) {
      case _ScanState.success:
        return '¡Huella vinculada!';
      case _ScanState.scanning:
        return 'Escaneando huella...';
      case _ScanState.unavailable:
        return 'Sensor no disponible';
      default:
        return 'Vincula tu huella dactilar';
    }
  }

  String get _subtitle {
    switch (_state) {
      case _ScanState.success:
        return 'Desde ahora podrás entrar a PaySpeaker con solo tocar el sensor.';
      case _ScanState.scanning:
        return 'Apoya el dedo en el sensor de tu teléfono y mantenlo hasta que vibre.';
      case _ScanState.unavailable:
        return _message;
      case _ScanState.error:
        return _message;
      default:
        return 'Desbloquea la app al instante sin escribir tu PIN. Tu huella nunca sale de este teléfono.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = _state == _ScanState.scanning || _state == _ScanState.checking || _state == _ScanState.success;

    return PopScope(
      canPop: !widget.fromOnboarding,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && widget.fromOnboarding && !busy) _finish(linked: false);
      },
      child: Scaffold(
        appBar: widget.fromOnboarding ? null : const AppSubpageBar(title: 'Desbloqueo biométrico'),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Column(
              children: [
                if (widget.fromOnboarding) ...[
                  const StepProgressHeader(stepText: 'Extra: Seguridad biométrica', progress: 1.0),
                  const SizedBox(height: 36),
                ] else
                  const SizedBox(height: AppSpacing.lg),
                _FingerprintScanner(animation: _animation, state: _state),
                const SizedBox(height: AppSpacing.xxl),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Text(
                    _title,
                    key: ValueKey(_title),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.headline,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  _subtitle,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body.copyWith(
                    color: _state == _ScanState.error ? AppColors.dangerRed : AppColors.textGrey,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                const _StepsCard(),
              ],
            ),
          ),
        ),
        bottomNavigationBar: BottomActionBar(
          children: [
            if (_state == _ScanState.unavailable)
              PrimaryButton(
                text: widget.fromOnboarding ? 'Continuar con PIN' : 'Volver',
                onPressed: () => _finish(linked: false),
              )
            else
              PrimaryButton(
                text: _state == _ScanState.error ? 'Intentar de nuevo' : 'Escanear huella',
                icon: Icons.fingerprint,
                isLoading: busy,
                onPressed: _startScan,
              ),
            if (widget.fromOnboarding && _state != _ScanState.unavailable)
              TextButton(
                onPressed: busy ? null : () => _finish(linked: false),
                child: const Text('Omitir por ahora', style: AppTextStyles.link),
              ),
          ],
        ),
      ),
    );
  }
}

class _FingerprintScanner extends StatelessWidget {
  final Animation<double> animation;
  final _ScanState state;

  const _FingerprintScanner({required this.animation, required this.state});

  static const _size = 180.0;
  static const _core = 116.0;

  @override
  Widget build(BuildContext context) {
    final success = state == _ScanState.success;
    final scanning = state == _ScanState.scanning;
    final error = state == _ScanState.error;
    final accent = error ? AppColors.dangerRed : AppColors.primaryGreen;

    return SizedBox(
      width: _size,
      height: _size,
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          final t = animation.value;
          return Stack(
            alignment: Alignment.center,
            children: [
              if (!success && state != _ScanState.unavailable)
                for (final offset in const [0.0, 0.5])
                  _PulseRing(progress: (t + offset) % 1, color: accent, intense: scanning),
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: _core,
                height: _core,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: success ? AppColors.primaryGreen : AppColors.softMintBg,
                  border: Border.all(
                    color: error ? AppColors.dangerRed : AppColors.softMintBorder,
                    width: 2,
                  ),
                  boxShadow: AppShadows.soft,
                ),
                child: ClipOval(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
                        child: Icon(
                          success ? Icons.check_rounded : Icons.fingerprint,
                          key: ValueKey(success),
                          size: 64,
                          color: success
                              ? Colors.white
                              : (state == _ScanState.unavailable ? AppColors.hintGrey : accent),
                        ),
                      ),
                      if (scanning)
                        Positioned(
                          top: _core * (0.12 + 0.76 * (t < 0.5 ? t * 2 : (1 - t) * 2)),
                          left: 12,
                          right: 12,
                          child: Container(
                            height: 3,
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.all(Radius.circular(2)),
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.primaryGreen.withValues(alpha: 0),
                                  AppColors.primaryGreen,
                                  AppColors.primaryGreen.withValues(alpha: 0),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PulseRing extends StatelessWidget {
  final double progress;
  final Color color;
  final bool intense;

  const _PulseRing({required this.progress, required this.color, required this.intense});

  @override
  Widget build(BuildContext context) {
    final size = _FingerprintScanner._core + (_FingerprintScanner._size - _FingerprintScanner._core) * progress;
    final opacity = (1 - progress) * (intense ? 0.55 : 0.3);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color.withValues(alpha: opacity), width: intense ? 3 : 2),
      ),
    );
  }
}

class _StepsCard extends StatelessWidget {
  const _StepsCard();

  static const _steps = [
    (Icons.touch_app_outlined, 'Toca "Escanear huella"'),
    (Icons.fingerprint, 'Apoya el dedo registrado en Android'),
    (Icons.verified_user_outlined, 'Listo: desbloqueo sin PIN'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: AppSpacing.cardPadding,
      decoration: AppDecorations.card(),
      child: Column(
        children: [
          for (var i = 0; i < _steps.length; i++) ...[
            if (i > 0) const Divider(height: 20),
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(color: AppColors.softMintBg, shape: BoxShape.circle),
                  child: Icon(_steps[i].$1, size: 18, color: AppColors.primaryGreen),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: Text(_steps[i].$2, style: AppTextStyles.label)),
                Text('${i + 1}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.hintGrey)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
