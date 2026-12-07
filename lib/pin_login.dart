import 'package:flutter/material.dart';

import 'dashboard.dart';
import 'recover_pin.dart';
import 'services/app_settings.dart';
import 'services/biometric_service.dart';
import 'theme/app_theme.dart';
import 'widgets/common_widgets.dart';
import 'widgets/pin_keypad.dart';

class PinLogin extends StatefulWidget {
  const PinLogin({super.key});

  @override
  State<PinLogin> createState() => _PinLoginState();
}

class _PinLoginState extends State<PinLogin> {
  final _settings = AppSettings.instance;
  String _enteredPin = '';
  bool _hasError = false;
  bool _authenticating = false;

  @override
  void initState() {
    super.initState();
    if (_settings.biometricEnabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _onFingerprintPressed());
    }
  }

  void _onNumberPressed(String number) {
    if (_enteredPin.length >= 4) return;
    setState(() {
      _hasError = false;
      _enteredPin += number;
    });
    if (_enteredPin.length == 4) _verifyPin();
  }

  void _onBackspace() {
    if (_enteredPin.isEmpty) return;
    setState(() {
      _hasError = false;
      _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
    });
  }

  void _goToDashboard() {
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardScreen()));
  }

  void _verifyPin() {
    if (_settings.verifyPin(_enteredPin)) {
      _goToDashboard();
      return;
    }
    setState(() => _hasError = true);
    showAppSnackBar(context, 'PIN incorrecto. Inténtalo de nuevo.', isError: true);
    Future.delayed(const Duration(milliseconds: 450), () {
      if (mounted) setState(() => _enteredPin = '');
    });
  }

  Future<void> _onFingerprintPressed() async {
    if (_authenticating) return;
    if (!_settings.biometricEnabled) {
      showAppSnackBar(context, 'Huella no vinculada. Ingresa con tu PIN y actívala en Ajustes.');
      return;
    }

    _authenticating = true;
    final result = await BiometricService.instance.authenticate(reason: 'Desbloquea PaySpeaker con tu huella');
    _authenticating = false;
    if (!mounted) return;

    if (result == BiometricResult.success) {
      _goToDashboard();
    } else if (result != BiometricResult.cancelled) {
      showAppSnackBar(context, BiometricService.messageFor(result), isError: true);
    }
  }

  void _goToRecoverPin() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const RecoverPin()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl, vertical: 20),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight - 40),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    const Spacer(flex: 2),
                    const IconBadge(icon: Icons.campaign_rounded, size: 64),
                    const SizedBox(height: AppSpacing.xl),
                    const Text('Ingresa tu PIN de seguridad', style: AppTextStyles.headline, textAlign: TextAlign.center),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '${_settings.businessName} • ${_settings.managerName}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 13.5, color: AppColors.textGrey),
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    PinDotsIndicator(filledCount: _enteredPin.length, hasError: _hasError),
                    const SizedBox(height: 36),
                    NumericKeypad(
                      onNumberTap: _onNumberPressed,
                      onBackspaceTap: _onBackspace,
                      onFingerprintTap: _onFingerprintPressed,
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    TextButton(
                      onPressed: _goToRecoverPin,
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              '¿Olvidaste tu PIN? Recupéralo aquí',
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.link,
                            ),
                          ),
                          SizedBox(width: 6),
                          Icon(Icons.arrow_forward, size: 16, color: AppColors.primaryGreen),
                        ],
                      ),
                    ),
                    const Spacer(flex: 2),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
