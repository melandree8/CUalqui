import 'package:flutter/material.dart';

import 'services/app_settings.dart';
import 'theme/app_theme.dart';
import 'widgets/common_widgets.dart';

class EditarComercioScreen extends StatefulWidget {
  final String businessName;
  final String businessType;
  final String managerName;

  const EditarComercioScreen({
    super.key,
    required this.businessName,
    required this.businessType,
    required this.managerName,
  });

  @override
  State<EditarComercioScreen> createState() => _EditarComercioScreenState();
}

class _EditarComercioScreenState extends State<EditarComercioScreen> {
  late final TextEditingController _businessController;
  late final TextEditingController _managerController;
  late String _selectedType;

  @override
  void initState() {
    super.initState();
    _businessController = TextEditingController(text: widget.businessName);
    _managerController = TextEditingController(text: widget.managerName);
    _selectedType = AppSettings.businessTypes.contains(widget.businessType)
        ? widget.businessType
        : AppSettings.businessTypes.first;
  }

  @override
  void dispose() {
    _businessController.dispose();
    _managerController.dispose();
    super.dispose();
  }

  void _saveChanges() {
    if (_businessController.text.trim().isEmpty || _managerController.text.trim().isEmpty) {
      showAppSnackBar(context, 'El nombre del negocio y del encargado no pueden quedar vacíos.', isError: true);
      return;
    }
    Navigator.pop(context, {
      'businessName': _businessController.text.trim(),
      'businessType': _selectedType,
      'managerName': _managerController.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppSubpageBar(title: 'Editar datos del comercio'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.screenH),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: AppSpacing.cardPadding,
                decoration: AppDecorations.mint(),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.softMintBorder),
                      ),
                      child: const Icon(Icons.storefront_outlined, color: AppColors.primaryGreen, size: 24),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Información de Facturación y Reportes',
                            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: AppColors.darkGreen),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Modifica los datos que identifican tu terminal de cobro.',
                            style: TextStyle(fontSize: 12, color: AppColors.textGrey, height: 1.3),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              const Text('Nombre del negocio o comercio', style: AppTextStyles.label),
              const SizedBox(height: AppSpacing.sm),
              _buildTextField(controller: _businessController, icon: Icons.storefront_outlined),
              const SizedBox(height: 18),
              const Text('Tipo de comercio', style: AppTextStyles.label),
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: AppDecorations.input(),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedType,
                    isExpanded: true,
                    borderRadius: AppRadius.inputRadius,
                    icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.textGrey),
                    style: const TextStyle(fontSize: 15, color: AppColors.darkGreen, fontWeight: FontWeight.w500),
                    items: AppSettings.businessTypes
                        .map((type) => DropdownMenuItem(
                              value: type,
                              child: Row(
                                children: [
                                  const Icon(Icons.category_outlined, size: 20, color: AppColors.textGrey),
                                  const SizedBox(width: AppSpacing.md),
                                  Text(type),
                                ],
                              ),
                            ))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedType = val);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text('Nombre del encargado', style: AppTextStyles.label),
              const SizedBox(height: AppSpacing.sm),
              _buildTextField(controller: _managerController, icon: Icons.badge_outlined),
              const SizedBox(height: AppSpacing.xl),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: AppDecorations.input(),
                child: const InfoNote(
                  iconColor: AppColors.primaryGreen,
                  text:
                      'Estos datos aparecerán en el encabezado de tus reportes exportados y en el saludo inicial de la aplicación.',
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomActionBar(
        children: [PrimaryButton(text: 'Guardar cambios', icon: Icons.check, onPressed: _saveChanges)],
      ),
    );
  }

  Widget _buildTextField({required TextEditingController controller, required IconData icon}) {
    return TextField(
      controller: controller,
      textCapitalization: TextCapitalization.words,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.darkGreen),
      decoration: InputDecoration(prefixIcon: Icon(icon, color: AppColors.textGrey, size: 20)),
    );
  }
}
