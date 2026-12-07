import 'package:flutter/material.dart';

import 'services/app_settings.dart';
import 'theme/app_theme.dart';
import 'widgets/common_widgets.dart';
import 'widgets/pin_keypad.dart';

enum _PinStep { current, create, confirm }

/// Cambia el PIN de 4 dígitos. Con [requireCurrentPin] en false (flujo de
/// recuperación) se omite la validación del PIN actual. Devuelve `true` al guardar.
class CambiarPin extends StatefulWidget {
  final bool requireCurrentPin;

  const CambiarPin({super.key, this.requireCurrentPin = true});

  @override
  State<CambiarPin> createState() => _CambiarPinState();
}

class _CambiarPinState extends State<CambiarPin> {
  static const _pinLength = 4;

  final _settings = AppSettings.instance;
  late _PinStep _step;
  String _entered = '';
  String _newPin = '';
  String _currentPin = '';
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _step = widget.requireCurrentPin ? _PinStep.current : _PinStep.create;
  }

  List<_PinStep> get _steps =>
      widget.requireCurrentPin ? _PinStep.values : const [_PinStep.create, _PinStep.confirm];

  int get _stepIndex => _steps.indexOf(_step);

  String get _title {
    switch (_step) {
      case _PinStep.current:
        return 'Ingresa tu PIN actual';
      case _PinStep.create:
        return 'Crea tu nuevo PIN';
      case _PinStep.confirm:
        return 'Confirma tu nuevo PIN';
    }
  }

  String get _subtitle {
    switch (_step) {
      case _PinStep.current:
        return 'Valida tu identidad antes de actualizar la clave de acceso.';
      case _PinStep.create:
        return 'Elige 4 dígitos fáciles de recordar y difíciles de adivinar.';
      case _PinStep.confirm:
        return 'Vuelve a escribir los mismos 4 dígitos para guardarlos.';
    }
  }

  void _onNumber(String n) {
    if (_entered.length >= _pinLength || _saving) return;
    setState(() {
      _error = null;
      _entered += n;
    });
    if (_entered.length == _pinLength) {
      Future.delayed(const Duration(milliseconds: 150), _processStep);
    }
  }

  void _onBackspace() {
    if (_entered.isEmpty) return;
    setState(() {
      _error = null;
      _entered = _entered.substring(0, _entered.length - 1);
    });
  }

  static bool _isWeak(String pin) {
    if (pin.split('').toSet().length == 1) return true;
    const sequences = '0123456789';
    return sequences.contains(pin) || sequences.split('').reversed.join().contains(pin);
  }

  void _fail(String message) {
    setState(() => _error = message);
    Future.delayed(const Duration(milliseconds: 450), () {
      if (mounted) setState(() => _entered = '');
    });
  }

  void _advanceTo(_PinStep next) {
    setState(() {
      _step = next;
      _entered = '';
      _error = null;
    });
  }

  Future<void> _processStep() async {
    if (!mounted || _entered.length != _pinLength) return;
    switch (_step) {
      case _PinStep.current:
        if (_settings.verifyPin(_entered)) {
          _currentPin = _entered;
          _advanceTo(_PinStep.create);
        } else {
          _fail('El PIN actual no es correcto.');
        }
      case _PinStep.create:
        if (_isWeak(_entered)) {
          _fail('PIN muy fácil. Evita repetidos o secuencias como 1234.');
        } else if (widget.requireCurrentPin && _entered == _currentPin) {
          _fail('El nuevo PIN debe ser distinto al actual.');
        } else {
          _newPin = _entered;
          _advanceTo(_PinStep.confirm);
        }
      case _PinStep.confirm:
        if (_entered != _newPin) {
          _newPin = '';
          _fail('Los PIN no coinciden. Vuelve a crearlo.');
          Future.delayed(const Duration(milliseconds: 500), () {
            if (mounted) _advanceTo(_PinStep.create);
          });
          return;
        }
        setState(() => _saving = true);
        await _settings.setPin(_newPin);
        if (!mounted) return;
        showAppSnackBar(context, 'PIN de seguridad actualizado correctamente.');
        Navigator.pop(context, true);
    }
  }

  void _onBack() {
    if (_stepIndex > 0 && !_saving) {
      _advanceTo(_steps[_stepIndex - 1]);
    } else {
      Navigator.pop(context, false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _stepIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.darkGreen),
            onPressed: _onBack,
          ),
          title: Text(widget.requireCurrentPin ? 'Cambiar PIN de seguridad' : 'Restablecer PIN'),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(color: AppColors.cardBorder, height: 1),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, 20, AppSpacing.xxl, 24),
            child: Column(
              children: [
                _StepIndicator(total: _steps.length, current: _stepIndex),
                const SizedBox(height: AppSpacing.xxl),
                IconBadge(
                  icon: _step == _PinStep.current ? Icons.lock_outline : Icons.lock_reset_rounded,
                  size: 64,
                ),
                const SizedBox(height: 18),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: Column(
                    key: ValueKey(_step),
                    children: [
                      Text(_title, style: AppTextStyles.headline, textAlign: TextAlign.center),
                      const SizedBox(height: AppSpacing.sm),
                      Text(_subtitle, style: AppTextStyles.bodySmall, textAlign: TextAlign.center),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                PinDotsIndicator(filledCount: _entered.length, hasError: _error != null),
                SizedBox(
                  height: 40,
                  child: Center(
                    child: _error == null
                        ? null
                        : Text(
                            _error!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 12.5, color: AppColors.dangerRed, fontWeight: FontWeight.w600),
                          ),
                  ),
                ),
                NumericKeypad(onNumberTap: _onNumber, onBackspaceTap: _onBackspace),
                const SizedBox(height: AppSpacing.xl),
                const InfoNote(
                  icon: Icons.verified_user_outlined,
                  iconColor: AppColors.primaryGreen,
                  text: 'El PIN protege el acceso a la app y la exportación de tus reportes.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  final int total;
  final int current;

  const _StepIndicator({required this.total, required this.current});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(total, (i) {
        final active = i <= current;
        return Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 6,
            margin: EdgeInsets.only(right: i == total - 1 ? 0 : AppSpacing.sm),
            decoration: BoxDecoration(
              color: active ? AppColors.primaryGreen : AppColors.progressBg,
              borderRadius: const BorderRadius.all(Radius.circular(10)),
            ),
          ),
        );
      }),
    );
  }
}
