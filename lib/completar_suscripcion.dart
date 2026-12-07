import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'theme/app_theme.dart';

class CompletarSuscripcionScreen extends StatefulWidget {
  final bool isAnnual;
  final String amount;

  const CompletarSuscripcionScreen({
    super.key,
    required this.isAnnual,
    required this.amount,
  });

  @override
  State<CompletarSuscripcionScreen> createState() =>
      _CompletarSuscripcionScreenState();
}

class _CompletarSuscripcionScreenState
    extends State<CompletarSuscripcionScreen> {
  bool _payWithYapePlin = true;
  final _licenseController = TextEditingController(text: 'PRO-2026-8492');

  @override
  void dispose() {
    _licenseController.dispose();
    super.dispose();
  }

  void _copyPhoneNumber() {
    Clipboard.setData(const ClipboardData(text: '999888777'));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Número 999 888 777 copiado al portapapeles'),
        backgroundColor: AppColors.darkGreen,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _confirmAndActivate() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🎉 ¡Suscripción PaySpeaker PRO activada!'),
        backgroundColor: AppColors.primaryGreen,
      ),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.darkGreen),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Completar suscripción',
          style: TextStyle(
            color: AppColors.darkGreen,
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppColors.cardBorder, height: 1),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. RESUMEN DEL PLAN SELECCIONADO
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.softMintBg,
                  borderRadius: AppRadius.featuredRadius,
                  border: Border.all(color: AppColors.softMintBorder),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primaryGreen,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            widget.isAnnual ? 'PRO ANUAL' : 'PRO MENSUAL',
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'PaySpeaker PRO',
                          style: TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGreen,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.isAnnual
                              ? 'Acceso ilimitado por 12 meses'
                              : 'Acceso ilimitado por 1 mes',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textGrey,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'S/ ${widget.amount}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGreen,
                          ),
                        ),
                        Text(
                          widget.isAnnual ? 'Pago único anual' : 'Cobro mensual',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryGreen,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              const Text(
                'ELIGE CÓMO PAGAR',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textGrey,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 12),

              // 2. OPCIÓN A: GOOGLE PLAY
              GestureDetector(
                onTap: () => setState(() => _payWithYapePlin = false),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: AppRadius.cardRadius,
                    border: Border.all(
                      color: !_payWithYapePlin
                          ? AppColors.primaryGreen
                          : AppColors.cardBorder,
                      width: !_payWithYapePlin ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: const Icon(Icons.credit_card,
                            color: AppColors.darkGreen, size: 20),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Google Play (Tarjeta de débito/crédito)',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                                color: AppColors.darkGreen,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Activación automática e inmediata con tu cuenta',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textGrey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        !_payWithYapePlin
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        color: !_payWithYapePlin
                            ? AppColors.primaryGreen
                            : AppColors.textGrey,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 3. OPCIÓN B: TRANSFERENCIA CON YAPE O PLIN
              GestureDetector(
                onTap: () => setState(() => _payWithYapePlin = true),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: AppRadius.featuredRadius,
                    border: Border.all(
                      color: _payWithYapePlin
                          ? AppColors.primaryGreen
                          : AppColors.cardBorder,
                      width: _payWithYapePlin ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.softMintBg,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.qr_code_2,
                                color: AppColors.primaryGreen, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Text(
                                      'Transferencia con Yape o Plin',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.darkGreen,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.softMintBg,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                            color: AppColors.softMintBorder),
                                      ),
                                      child: const Text(
                                        'Perú',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.primaryGreen,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                const Text(
                                  'Sin comisiones bancarias extras',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textGrey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            _payWithYapePlin
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            color: _payWithYapePlin
                                ? const Color(0xFF1D4ED8)
                                : AppColors.textGrey,
                          ),
                        ],
                      ),

                      if (_payWithYapePlin) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: AppRadius.inputRadius,
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 78,
                                    height: 78,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                          color: AppColors.softMintBorder),
                                    ),
                                    child: const Icon(
                                      Icons.qr_code_2_rounded,
                                      size: 62,
                                      color: AppColors.darkGreen,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Titular: PaySpeaker SAC',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textGrey,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            const Text(
                                              '999 888\n777',
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.darkGreen,
                                                height: 1.15,
                                              ),
                                            ),
                                            OutlinedButton.icon(
                                              onPressed: _copyPhoneNumber,
                                              icon: const Icon(Icons.copy,
                                                  size: 14,
                                                  color:
                                                      AppColors.primaryGreen),
                                              label: const Text(
                                                'Copiar',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color:
                                                      AppColors.primaryGreen,
                                                ),
                                              ),
                                              style: OutlinedButton.styleFrom(
                                                backgroundColor: Colors.white,
                                                side: const BorderSide(
                                                    color: AppColors.softMintBorder),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: 6),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          'Yapea o plinea S/ ${widget.amount} y copia tu código',
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: AppColors.textGrey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(
                                  height: 24, color: AppColors.cardBorder),
                              const Text(
                                'Ingresar código de licencia recibido',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.darkGreen,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: _licenseController,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.darkGreen,
                                  letterSpacing: 0.6,
                                ),
                                decoration: const InputDecoration(
                                  prefixIcon: Icon(Icons.vpn_key_outlined,
                                      size: 18, color: AppColors.textGrey),
                                  contentPadding:
                                      EdgeInsets.symmetric(vertical: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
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
            color: Colors.white,
            border: Border(
                top: BorderSide(color: AppColors.cardBorder, width: 1)),
          ),
          child: SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: _confirmAndActivate,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: AppRadius.inputRadius,
                ),
              ),
              child: const Text(
                'Confirmar y activar Pro',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}