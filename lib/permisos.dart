import 'package:flutter/material.dart';

import 'pin_login.dart';
import 'registrar_huella.dart';
import 'services/biometric_service.dart';
import 'services/payment_capture_service.dart';
import 'services/tts_service.dart';
import 'theme/app_theme.dart';
import 'widgets/common_widgets.dart';

class Permisos extends StatefulWidget {
  const Permisos({super.key});

  @override
  State<Permisos> createState() => _PermisosState();
}

class _PermisosState extends State<Permisos> with WidgetsBindingObserver {
  final _tts = TtsService.instance;
  final _capture = PaymentCaptureService.instance;
  bool _notificationsEnabled = false;
  bool _backgroundEnabled = false;
  bool _finishing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshPermissions();
  }

  Future<void> _refreshPermissions() async {
    final notifications = await _capture.isNotificationAccessGranted();
    final battery = await _capture.isIgnoringBatteryOptimizations();
    if (!mounted) return;
    setState(() {
      _notificationsEnabled = notifications;
      _backgroundEnabled = battery;
    });
  }

  void _onTestVoice() => _tts.speakSample();

  Future<void> _onNotificationsChanged(bool enable) async {
    if (enable) {
      await _capture.openNotificationAccessSettings();
      if (!mounted) return;
      showAppSnackBar(context, 'Activa PaySpeaker en la lista de acceso a notificaciones.');
    } else {
      await _capture.openNotificationAccessSettings();
    }
  }

  Future<void> _onBatteryChanged(bool enable) async {
    if (enable) {
      await _capture.requestIgnoreBatteryOptimizations();
    } else {
      showAppSnackBar(context, 'Para restringir la batería, hazlo desde Ajustes de Android.');
    }
  }

  Future<void> _onFinish() async {
    if (!_notificationsEnabled) {
      showAppSnackBar(
        context,
        'Activa la lectura de notificaciones. Sin eso PaySpeaker no puede oír tus Yapes.',
        isError: true,
      );
      await _capture.openNotificationAccessSettings();
      return;
    }

    setState(() => _finishing = true);
    await _tts.stop();
    await _capture.syncSettings();
    final canLinkFingerprint = await BiometricService.instance.isAvailable();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => canLinkFingerprint ? const RegistrarHuella(fromOnboarding: true) : const PinLogin(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const StepProgressHeader(stepText: 'Paso 2 de 2: Permisos de voz', progress: 1.0),
              const SizedBox(height: 24),
              const Text(
                'Permisos necesarios',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.darkGreen, letterSpacing: -0.4),
              ),
              const SizedBox(height: AppSpacing.sm),
              const Text(
                'PaySpeaker no registra el pago a mano: lee el aviso de Yape o Plin, lo dice en voz alta y lo guarda solo.',
                style: AppTextStyles.body,
              ),
              const SizedBox(height: 24),
              _PermissionCard(
                icon: Icons.notifications_active_outlined,
                title: 'Lectura de notificaciones',
                description:
                    'Abre los ajustes de Android y activa PaySpeaker. Así captura el nombre y el monto cuando te yapearon.',
                statusIcon: Icons.check_circle_outline,
                statusText: _notificationsEnabled ? 'Permiso concedido' : 'Toca para activarlo en Android',
                value: _notificationsEnabled,
                onChanged: _onNotificationsChanged,
              ),
              const SizedBox(height: AppSpacing.lg),
              _PermissionCard(
                icon: Icons.battery_charging_full_outlined,
                title: 'Ejecución en segundo plano',
                description:
                    'Quita las restricciones de batería para que la voz suene con la pantalla apagada o el celular bloqueado.',
                statusIcon: Icons.bolt,
                statusText: _backgroundEnabled ? 'Sin restricciones de batería' : 'Toca para quitar el ahorro',
                value: _backgroundEnabled,
                onChanged: _onBatteryChanged,
              ),
              const SizedBox(height: AppSpacing.lg),
              _VoiceTestCard(onListenPressed: _onTestVoice),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomActionBar(
        children: [
          SizedBox(
            width: AppSpacing.maxButtonWidth,
            height: AppSpacing.secondaryButtonHeight,
            child: OutlinedButton.icon(
              onPressed: _onTestVoice,
              style: AppButtonStyles.outlined,
              icon: const Icon(Icons.volume_up_outlined, color: AppColors.primaryGreen, size: 22),
              label: const Text('Probar voz ahora'),
            ),
          ),
          PrimaryButton(
            text: 'Finalizar y entrar',
            icon: Icons.check,
            isLoading: _finishing,
            onPressed: _onFinish,
          ),
        ],
      ),
    );
  }
}

class _PermissionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final IconData statusIcon;
  final String statusText;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _PermissionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.statusIcon,
    required this.statusText,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = value ? AppColors.primaryGreen : AppColors.warning;

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: AppDecorations.featured(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(color: AppColors.softMintBg, shape: BoxShape.circle),
            child: Icon(icon, color: AppColors.primaryGreen, size: 22),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold, color: AppColors.darkGreen)),
                const SizedBox(height: 6),
                Text(description, style: AppTextStyles.bodySmall),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(statusIcon, size: 16, color: statusColor),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        statusText,
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: statusColor),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _VoiceTestCard extends StatelessWidget {
  final VoidCallback onListenPressed;

  const _VoiceTestCard({required this.onListenPressed});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: TtsService.instance.isSpeaking,
      builder: (context, speaking, _) {
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: AppDecorations.mint(),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(color: AppColors.primaryGreen, shape: BoxShape.circle),
                child: Icon(speaking ? Icons.graphic_eq : Icons.record_voice_over, color: Colors.white, size: 22),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      speaking ? 'Reproduciendo voz...' : 'Prueba de motor de voz',
                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: AppColors.darkGreen),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '"${TtsService.instance.buildPaymentPhrase('Juan Pérez', 25)}"',
                      style: const TextStyle(fontSize: 12, color: AppColors.textGrey, height: 1.3),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              OutlinedButton.icon(
                onPressed: onListenPressed,
                icon: const Icon(Icons.play_arrow_outlined, size: 18),
                label: const Text('Escuchar'),
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.surface,
                  foregroundColor: AppColors.darkGreen,
                  side: const BorderSide(color: AppColors.cardBorder),
                  textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  minimumSize: Size.zero,
                  shape: const RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
