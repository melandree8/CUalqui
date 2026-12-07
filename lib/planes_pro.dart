import 'package:flutter/material.dart';

import 'completar_suscripcion.dart';
import 'theme/app_theme.dart';
import 'widgets/common_widgets.dart';

class PlanesProScreen extends StatefulWidget {
  const PlanesProScreen({super.key});

  @override
  State<PlanesProScreen> createState() => _PlanesProScreenState();
}

class _PlanesProScreenState extends State<PlanesProScreen> {
  bool _isAnnualSelected = true;

  Future<void> _continueToPayment() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CompletarSuscripcionScreen(
          isAnnual: _isAnnualSelected,
          amount: _isAnnualSelected ? '89.00' : '9.90',
        ),
      ),
    );

    if (result == true && mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedAmount = _isAnnualSelected ? '89.00' : '9.90';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.darkGreen),
          onPressed: () => Navigator.pop(context),
        ),
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.softMintBg,
            borderRadius: AppRadius.featuredRadius,
            border: Border.all(color: AppColors.softMintBorder),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.workspace_premium_outlined,
                  size: 16, color: AppColors.primaryGreen),
              SizedBox(width: 6),
              Text(
                'PAYSPEAKER PRO',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppColors.cardBorder, height: 1),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
          child: Column(
            children: [
              const Text(
                'Cobra sin límites en tu negocio',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Desbloquea anuncios ilimitados, todas\nlas billeteras y reportes completos.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  color: AppColors.textGrey,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 24),

              // OPCIÓN 1: PLAN ANUAL (Con etiqueta flotante AHORRA 25%)
              Stack(
                clipBehavior: Clip.none,
                children: [
                  _PlanOptionCard(
                    isSelected: _isAnnualSelected,
                    title: 'Plan Anual',
                    badgeText: 'Recomendado',
                    subtitle: 'Equivale a S/ 7.40 al mes',
                    price: 'S/ 89.00',
                    period: '/ año',
                    onTap: () => setState(() => _isAnnualSelected = true),
                  ),
                  Positioned(
                    top: -10,
                    right: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.primaryGreen,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'AHORRA 25%',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // OPCIÓN 2: PLAN MENSUAL
              _PlanOptionCard(
                isSelected: !_isAnnualSelected,
                title: 'Plan Mensual',
                subtitle: 'Facturación mensual flexible',
                price: 'S/ 9.90',
                period: '/ mes',
                onTap: () => setState(() => _isAnnualSelected = false),
              ),
              const SizedBox(height: 22),

              // LISTA DE BENEFICIOS INCLUIDOS
              Container(
                padding: const EdgeInsets.all(18),
                decoration: AppDecorations.featured(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TODO LO QUE INCLUYE PAYSPEAKER PRO:',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textGrey,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _benefitItem(
                      'Anuncios de voz ilimitados',
                      ' las 24 horas del día sin interrupciones.',
                    ),
                    const SizedBox(height: 12),
                    _benefitItem(
                      'Lectura simultánea',
                      ' de Yape, Plin, BCP, Interbank y BBVA.',
                    ),
                    const SizedBox(height: 12),
                    _benefitItem(
                      'Historial completo',
                      ' por día, mes y año sin restricciones de tiempo.',
                    ),
                    const SizedBox(height: 12),
                    _benefitItem(
                      'Exportación de cierre de caja',
                      ' en reportes detallados PDF y Excel.',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: EdgeInsets.fromLTRB(
              20, 12, 20, 12),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(
                top: BorderSide(color: AppColors.cardBorder, width: 1)),
          ),
          child: GradientActionButton(
            label: 'Continuar al pago ( S/$selectedAmount)',
            icon: Icons.arrow_forward,
            iconAlignment: IconAlignment.end,
            height: 52,
            onPressed: _continueToPayment,
          ),
        ),
      ),
    );
  }

  Widget _benefitItem(String boldPrefix, String restText) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.check_circle_outline,
            size: 18, color: AppColors.primaryGreen),
        const SizedBox(width: 10),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.darkGreen,
                height: 1.35,
              ),
              children: [
                TextSpan(
                  text: boldPrefix,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(text: restText),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PlanOptionCard extends StatelessWidget {
  final bool isSelected;
  final String title;
  final String? badgeText;
  final String subtitle;
  final String price;
  final String period;
  final VoidCallback onTap;

  const _PlanOptionCard({
    required this.isSelected,
    required this.title,
    this.badgeText,
    required this.subtitle,
    required this.price,
    required this.period,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.featuredRadius,
          border: Border.all(
            color:
                isSelected ? AppColors.primaryGreen : AppColors.cardBorder,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? AppColors.primaryGreen
                      : AppColors.cardBorder,
                  width: 2,
                ),
              ),
              alignment: Alignment.center,
              child: isSelected
                  ? Container(
                      width: 11,
                      height: 11,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primaryGreen,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkGreen,
                        ),
                      ),
                      if (badgeText != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.softMintBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            badgeText!,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryGreen,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textGrey,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  price,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkGreen,
                  ),
                ),
                Text(
                  period,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textGrey,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}