import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class PinDotsIndicator extends StatelessWidget {
  final int filledCount;
  final int length;
  final bool hasError;

  const PinDotsIndicator({super.key, required this.filledCount, this.length = 4, this.hasError = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(length, (index) {
        final isFilled = index < filledCount;
        final fill = hasError ? AppColors.dangerRed : AppColors.primaryGreen;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.symmetric(horizontal: 10),
          width: isFilled ? 24 : 18,
          height: isFilled ? 24 : 18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isFilled ? fill : Colors.transparent,
            border: Border.all(
              color: isFilled
                  ? (hasError ? AppColors.dangerRed.withValues(alpha: 0.3) : AppColors.softMintBorder)
                  : AppColors.inactiveDot,
              width: isFilled ? 3.5 : 2,
            ),
          ),
        );
      }),
    );
  }
}

/// Teclado numérico 3x4. Si [onFingerprintTap] es null, la tecla de huella se oculta.
class NumericKeypad extends StatelessWidget {
  final ValueChanged<String> onNumberTap;
  final VoidCallback onBackspaceTap;
  final VoidCallback? onFingerprintTap;

  const NumericKeypad({
    super.key,
    required this.onNumberTap,
    required this.onBackspaceTap,
    this.onFingerprintTap,
  });

  static const _gap = 14.0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _row(['1', '2', '3']),
        const SizedBox(height: _gap),
        _row(['4', '5', '6']),
        const SizedBox(height: _gap),
        _row(['7', '8', '9']),
        const SizedBox(height: _gap),
        Row(
          children: [
            Expanded(
              child: onFingerprintTap == null
                  ? const SizedBox(height: 62)
                  : _KeypadButton(
                      onTap: onFingerprintTap!,
                      isMintHighlighted: true,
                      semanticLabel: 'Desbloquear con huella',
                      child: const Icon(Icons.fingerprint, color: AppColors.primaryGreen, size: 28),
                    ),
            ),
            const SizedBox(width: _gap),
            Expanded(child: _number('0')),
            const SizedBox(width: _gap),
            Expanded(
              child: _KeypadButton(
                onTap: onBackspaceTap,
                semanticLabel: 'Borrar',
                child: const Icon(Icons.backspace_outlined, color: AppColors.textGrey, size: 22),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _row(List<String> numbers) {
    return Row(
      children: [
        Expanded(child: _number(numbers[0])),
        const SizedBox(width: _gap),
        Expanded(child: _number(numbers[1])),
        const SizedBox(width: _gap),
        Expanded(child: _number(numbers[2])),
      ],
    );
  }

  Widget _number(String n) {
    return _KeypadButton(
      onTap: () => onNumberTap(n),
      child: Text(
        n,
        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: AppColors.darkGreen),
      ),
    );
  }
}

class _KeypadButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final bool isMintHighlighted;
  final String? semanticLabel;

  const _KeypadButton({
    required this.child,
    required this.onTap,
    this.isMintHighlighted = false,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: isMintHighlighted ? AppColors.softMintBg : AppColors.surface,
        borderRadius: AppRadius.cardRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.cardRadius,
          splashColor: AppColors.primaryGreen.withValues(alpha: 0.12),
          child: Container(
            height: 62,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: AppRadius.cardRadius,
              border: Border.all(
                color: isMintHighlighted ? AppColors.softMintBorder : AppColors.cardBorder,
                width: isMintHighlighted ? 1.5 : 1,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
