import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'permisos.dart';
import 'services/app_settings.dart';
import 'theme/app_theme.dart';
import 'widgets/common_widgets.dart';

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  final _businessNameController = TextEditingController();
  final _managerNameController = TextEditingController();
  final _pinController = TextEditingController();

  String _selectedType = AppSettings.businessTypes.first;
  bool _saving = false;

  @override
  void dispose() {
    _businessNameController.dispose();
    _managerNameController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _onContinue() async {
    final business = _businessNameController.text.trim();
    final manager = _managerNameController.text.trim();
    final pin = _pinController.text;

    if (business.isEmpty || manager.isEmpty) {
      showAppSnackBar(context, 'Completa el nombre del negocio y del encargado.', isError: true);
      return;
    }
    if (pin.length != 4) {
      showAppSnackBar(context, 'El PIN debe tener exactamente 4 dígitos.', isError: true);
      return;
    }

    setState(() => _saving = true);
    await AppSettings.instance.register(
      businessName: business,
      businessType: _selectedType,
      managerName: manager,
      pin: pin,
    );
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const Permisos()));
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
              const StepProgressHeader(stepText: 'Paso 1 de 2: Configuración', progress: 0.5),
              const SizedBox(height: AppSpacing.xxl),
              const Text(
                'Configura tu comercio',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.darkGreen, letterSpacing: -0.4),
              ),
              const SizedBox(height: AppSpacing.sm),
              const Text(
                'Escribe los datos reales de tu negocio. Se guardan en este teléfono y no se pierden al cerrar la app.',
                style: AppTextStyles.body,
              ),
              const SizedBox(height: 24),
              _LabeledTextField(
                label: 'Nombre del negocio o comercio',
                hint: 'Nombre real de tu negocio',
                icon: Icons.storefront_outlined,
                controller: _businessNameController,
              ),
              const SizedBox(height: 18),
              _LabeledDropdown(
                label: 'Tipo de comercio',
                value: _selectedType,
                items: AppSettings.businessTypes,
                onChanged: (v) => setState(() => _selectedType = v ?? _selectedType),
              ),
              const SizedBox(height: 18),
              _LabeledTextField(
                label: 'Nombre del encargado',
                hint: 'Tu nombre o el del encargado',
                icon: Icons.badge_outlined,
                controller: _managerNameController,
              ),
              const SizedBox(height: 18),
              _LabeledTextField(
                label: 'PIN de seguridad (4 dígitos)',
                trailingLabel: 'Protege tus reportes',
                hint: '••••',
                icon: Icons.lock_outline,
                controller: _pinController,
                isPin: true,
              ),
              const SizedBox(height: AppSpacing.md),
              const InfoNote(
                icon: Icons.verified_user_outlined,
                iconColor: AppColors.primaryGreen,
                text: 'Este PIN te será solicitado al ingresar a la app o exportar datos.',
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomActionBar(
        children: [PrimaryButton(text: 'Continuar', onPressed: _onContinue, isLoading: _saving)],
      ),
    );
  }
}

class _LabeledTextField extends StatelessWidget {
  final String label;
  final String? trailingLabel;
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final bool isPin;

  const _LabeledTextField({
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    this.trailingLabel,
    this.isPin = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: Text(label, style: AppTextStyles.label)),
            if (trailingLabel != null) Text(trailingLabel!, style: AppTextStyles.caption),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: controller,
          obscureText: isPin,
          keyboardType: isPin ? TextInputType.number : TextInputType.text,
          textCapitalization: isPin ? TextCapitalization.none : TextCapitalization.words,
          inputFormatters: isPin
              ? [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)]
              : null,
          style: TextStyle(color: AppColors.darkGreen, fontSize: 15, letterSpacing: isPin ? 3.0 : 0.0),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: AppColors.textGrey, size: 22),
          ),
        ),
      ],
    );
  }
}

class _LabeledDropdown extends StatelessWidget {
  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  const _LabeledDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.label),
        const SizedBox(height: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          decoration: AppDecorations.input(),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              borderRadius: AppRadius.inputRadius,
              icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.textGrey),
              items: items
                  .map((type) => DropdownMenuItem(
                        value: type,
                        child: Row(
                          children: [
                            const Icon(Icons.category_outlined, color: AppColors.textGrey, size: 22),
                            const SizedBox(width: AppSpacing.md),
                            Text(type, style: const TextStyle(color: AppColors.darkGreen, fontSize: 15)),
                          ],
                        ),
                      ))
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
