import 'package:flutter/material.dart';

import 'cambiar_pin.dart';
import 'services/app_settings.dart';
import 'services/biometric_service.dart';
import 'theme/app_theme.dart';
import 'widgets/common_widgets.dart';

class RecoverPin extends StatefulWidget {
  const RecoverPin({super.key});

  @override
  State<RecoverPin> createState() => _RecoverPinState();
}

class _RecoverPinState extends State<RecoverPin> {
  final _managerController = TextEditingController();
  bool _authenticating = false;

  @override
  void dispose() {
    _managerController.dispose();
    super.dispose();
  }

  void _goToResetPin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const CambiarPin(requireCurrentPin: false)),
    );
  }

  Future<void> _onBiometricStart() async {
    setState(() => _authenticating = true);
    final result = await BiometricService.instance.authenticate(
      reason: 'Verifica tu identidad para restablecer el PIN de PaySpeaker',
    );
    if (!mounted) return;
    setState(() => _authenticating = false);

    if (result == BiometricResult.success) {
      _goToResetPin();
    } else if (result != BiometricResult.cancelled) {
      showAppSnackBar(context, BiometricService.messageFor(result), isError: true);
    }
  }

  void _onVerifyAndContinue() {
    final enteredName = _managerController.text.trim().toLowerCase();
    final registered = AppSettings.instance.managerName.trim().toLowerCase();

    if (enteredName.isEmpty) {
      showAppSnackBar(context, 'Por favor, ingresa el nombre del encargado registrado.', isError: true);
      return;
    }
    if (enteredName != registered) {
      showAppSnackBar(context, 'El nombre no coincide con el encargado configurado.', isError: true);
      return;
    }
    _goToResetPin();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppSubpageBar(title: 'Recuperar PIN de seguridad'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            children: [
              const IconBadge(icon: Icons.password_rounded),
              const SizedBox(height: 18),
              const Text('Recuperar PIN de seguridad', textAlign: TextAlign.center, style: AppTextStyles.headline),
              const SizedBox(height: AppSpacing.sm),
              const Text(
                'Verifica tu identidad usando el sensor biométrico del dispositivo o el nombre del encargado registrado para crear una nueva clave.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13.5, color: AppColors.textGrey, height: 1.4),
              ),
              const SizedBox(height: 24),
              _BiometricVerificationCard(onStartPressed: _onBiometricStart, isLoading: _authenticating),
              const SizedBox(height: 24),
              const _SectionDividerBadge(text: 'O VERIFICAR CON DATOS REGISTRADOS'),
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Nombre exacto del encargado registrado', style: AppTextStyles.label),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _managerController,
                textCapitalization: TextCapitalization.words,
                style: const TextStyle(color: AppColors.darkGreen, fontSize: 15),
                decoration: const InputDecoration(
                  hintText: 'Ej. Rodrigo Quispe',
                  prefixIcon: Icon(Icons.badge_outlined, color: AppColors.textGrey, size: 22),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const InfoNote(text: 'Debe coincidir con el nombre configurado en el comercio.'),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomActionBar(
        children: [PrimaryButton(text: 'Continuar y restablecer PIN', onPressed: _onVerifyAndContinue)],
      ),
    );
  }
}

class _BiometricVerificationCard extends StatelessWidget {
  final VoidCallback onStartPressed;
  final bool isLoading;

  const _BiometricVerificationCard({required this.onStartPressed, required this.isLoading});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      decoration: AppDecorations.featured(borderColor: AppColors.softMintBorder),
      child: Column(
        children: [
          const IconBadge(icon: Icons.fingerprint, size: 54, iconSize: 28),
          const SizedBox(height: 14),
          const Text('Verificación Biométrica', style: AppTextStyles.cardTitle),
          const SizedBox(height: 6),
          const Text(
            'Toca el sensor de tu teléfono para validar tu acceso instantáneamente',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: isLoading ? null : onStartPressed,
              style: AppButtonStyles.primary.copyWith(
                minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
                textStyle: const WidgetStatePropertyAll(TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              ),
              icon: isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primaryGreen),
                    )
                  : const Icon(Icons.fingerprint, size: 20),
              label: Text(isLoading ? 'Esperando sensor...' : 'Iniciar'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionDividerBadge extends StatelessWidget {
  final String text;

  const _SectionDividerBadge({required this.text});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        const Divider(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 4),
          decoration: const BoxDecoration(
            color: AppColors.tagGreyBg,
            borderRadius: BorderRadius.all(Radius.circular(6)),
          ),
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: AppColors.textGrey,
              letterSpacing: 0.4,
            ),
          ),
        ),
      ],
    );
  }
}
