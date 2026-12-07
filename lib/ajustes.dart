import 'package:flutter/material.dart';

import 'cambiar_pin.dart';
import 'editar_comercio.dart';
import 'pin_login.dart';
import 'planes_pro.dart';
import 'registrar_huella.dart';
import 'services/app_settings.dart';
import 'services/payment_capture_service.dart';
import 'services/tts_service.dart';
import 'theme/app_theme.dart';
import 'widgets/app_bottom_nav.dart';
import 'widgets/common_widgets.dart';

class _WalletApp {
  final String code;
  final String title;
  final String subtitle;
  final Color badgeBg;
  final Color badgeText;

  const _WalletApp(this.code, this.title, this.subtitle, this.badgeBg, this.badgeText);
}

class AjustesScreen extends StatefulWidget {
  const AjustesScreen({super.key});

  @override
  State<AjustesScreen> createState() => _AjustesScreenState();
}

class _AjustesScreenState extends State<AjustesScreen> {
  final _settings = AppSettings.instance;
  final _tts = TtsService.instance;

  static const _walletApps = [
    _WalletApp('YP', 'Yape (BCP)', 'Detección de pagos por QR y celular', Color(0xFFF3E8FF), Color(0xFF7E22CE)),
    _WalletApp('PL', 'Plin (Interbank / BBVA / Scotiabank)', 'Detección de transferencias inmediatas', Color(0xFFE0F2FE), Color(0xFF0284C7)),
    _WalletApp('BCP', 'Banca Móvil BCP', 'Alertas de abonos en cuenta corriente', Color(0xFFDBEAFE), Color(0xFF1D4ED8)),
    _WalletApp('IB', 'Interbank App', 'Avisos de transferencias entrantes', Color(0xFFDCFCE7), Color(0xFF15803D)),
    _WalletApp('BB', 'BBVA Perú', 'Notificaciones de abono móvil', Color(0xFFE0E7FF), Color(0xFF1E40AF)),
  ];

  int get _activeWalletsCount =>
      _walletApps.where((app) => _settings.isWalletEnabled(app.code)).length;

  Future<void> _openEditBusiness() async {
    final result = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(
        builder: (_) => EditarComercioScreen(
          businessName: _settings.businessName,
          businessType: _settings.businessType,
          managerName: _settings.managerName,
        ),
      ),
    );
    if (result == null) return;
    await _settings.updateBusiness(
      businessName: result['businessName']?.isNotEmpty == true ? result['businessName']! : _settings.businessName,
      businessType: result['businessType'] ?? _settings.businessType,
      managerName: result['managerName']?.isNotEmpty == true ? result['managerName']! : _settings.managerName,
    );
  }

  Future<void> _openProPlans() async {
    final activated = await Navigator.push(context, MaterialPageRoute(builder: (_) => const PlanesProScreen()));
    if (activated == true) await _settings.setProActive(true);
  }

  void _openChangePin() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const CambiarPin()));
  }

  Future<void> _onBiometricToggle(bool enable) async {
    if (!enable) {
      await _settings.setBiometricEnabled(false);
      if (mounted) showAppSnackBar(context, 'Desbloqueo biométrico desactivado.');
      return;
    }
    final linked = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const RegistrarHuella()),
    );
    if (linked == true && mounted) {
      showAppSnackBar(context, 'Huella vinculada. Ya puedes desbloquear sin PIN.');
    }
  }

  Future<void> _onSpeechRateChanged(double value) async {
    await _settings.setSpeechRate(value);
    await _tts.applySettings();
    await PaymentCaptureService.instance.syncSettings();
  }

  Future<void> _onPhraseChanged(String? id) async {
    if (id == null) return;
    await _settings.setPhraseId(id);
    await PaymentCaptureService.instance.syncSettings();
    _tts.speakSample();
  }

  Future<void> _onMaxVolumeChanged(bool value) async {
    await _settings.setForceMaxVolume(value);
    await PaymentCaptureService.instance.syncSettings();
    _tts.speakSample();
  }

  void _logout() {
    _tts.stop();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const PinLogin()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _settings,
          builder: (context, _) => SingleChildScrollView(
            padding: AppSpacing.screenPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Configuraciones',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: context.ps.text, letterSpacing: -0.4),
                ),
                const SizedBox(height: 4),
                Text(
                  'Ajusta la voz, apps vinculadas y seguridad del comercio',
                  style: TextStyle(fontSize: 13.5, color: context.ps.textMuted),
                ),
                const SizedBox(height: 18),
                _PlanStatusCard(isProActive: _settings.isProActive, onUpgradeTap: _openProPlans),
                const SizedBox(height: AppSpacing.xl),
                SectionHeader(
                  icon: Icons.account_balance_outlined,
                  title: 'Apps financieras a escuchar',
                  trailing: Text(
                    '$_activeWalletsCount activas',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: context.ps.accent),
                  ),
                ),
                const SizedBox(height: 10),
                _buildWalletsCard(),
                const SizedBox(height: AppSpacing.xl),
                const SectionHeader(icon: Icons.record_voice_over_outlined, title: 'Personalización de voz (TTS)'),
                const SizedBox(height: 10),
                _buildVoiceCard(),
                const SizedBox(height: AppSpacing.xl),
                const SectionHeader(icon: Icons.shield_outlined, title: 'Datos y seguridad'),
                const SizedBox(height: 10),
                _buildSecurityCard(),
                const SizedBox(height: AppSpacing.xl),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _logout,
                    style: AppButtonStyles.danger.copyWith(
                      backgroundColor: WidgetStatePropertyAll(context.ps.danger),
                    ),
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    label: const Text('Cerrar Sesión'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNavBar(current: AppTab.ajustes),
    );
  }

  Widget _buildWalletsCard() {
    final p = context.ps;
    return Material(
      color: p.card,
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: p.isDark ? 0.45 : 0.16),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.featuredRadius,
        side: BorderSide(color: p.featuredBorder, width: 1),
      ),
      child: Column(
        children: [
          for (var i = 0; i < _walletApps.length; i++) ...[
            if (i > 0) Divider(height: 1, indent: 16, endIndent: 16, color: p.hairline),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: _walletApps[i].badgeBg, shape: BoxShape.circle),
                    child: Text(
                      _walletApps[i].code,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _walletApps[i].badgeText),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _walletApps[i].title,
                          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: p.text),
                        ),
                        const SizedBox(height: 2),
                        Text(_walletApps[i].subtitle, style: TextStyle(fontSize: 11.5, color: p.textMuted)),
                      ],
                    ),
                  ),
                  Switch(
                    value: _settings.isWalletEnabled(_walletApps[i].code),
                    onChanged: (val) async {
                      await _settings.setWalletEnabled(_walletApps[i].code, val);
                      await PaymentCaptureService.instance.syncSettings();
                    },
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildVoiceCard() {
    const rates = AppSettings.speechRates;
    const rateLabels = ['0.75x Lenta', '1.0x Normal', '1.5x Rápida'];
    final rateIndex = rates.indexOf(_settings.speechRate).clamp(0, rates.length - 1);

    final p = context.ps;
    return Material(
      color: p.card,
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: p.isDark ? 0.45 : 0.16),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.featuredRadius,
        side: BorderSide(color: p.featuredBorder, width: 1),
      ),
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Velocidad de locución', style: AppTextStyles.label.copyWith(color: p.text)),
                Text(
                  const ['0.75x (Lenta)', '1.0x (Normal)', '1.5x (Rápida)'][rateIndex],
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: p.accent),
                ),
              ],
            ),
            Slider(
              value: rateIndex.toDouble(),
              min: 0,
              max: (rates.length - 1).toDouble(),
              divisions: rates.length - 1,
              onChanged: (val) => _onSpeechRateChanged(rates[val.round()]),
              onChangeEnd: (_) => _tts.speakSample(),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 0; i < rateLabels.length; i++)
                  Text(
                    rateLabels[i],
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: i == rateIndex ? FontWeight.bold : FontWeight.normal,
                      color: i == rateIndex ? p.accent : p.textMuted,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Formato de la frase anunciada', style: AppTextStyles.label.copyWith(color: p.text)),
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              decoration: BoxDecoration(
                color: p.surfaceMuted,
                borderRadius: AppRadius.inputRadius,
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _tts.currentFormat.id,
                  isExpanded: true,
                  borderRadius: AppRadius.inputRadius,
                  dropdownColor: p.card,
                  icon: Icon(Icons.keyboard_arrow_down, color: p.textMuted),
                  style: TextStyle(fontSize: 12.5, color: p.text, fontWeight: FontWeight.w500),
                  items: TtsService.phraseFormats
                      .map((f) => DropdownMenuItem(
                            value: f.id,
                            child: Text(f.label, overflow: TextOverflow.ellipsis),
                          ))
                      .toList(),
                  onChanged: _onPhraseChanged,
                ),
              ),
            ),
            Divider(height: 26, color: p.hairline),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Volumen de voz al 100%', style: AppTextStyles.label.copyWith(color: p.text)),
                      const SizedBox(height: 3),
                      Text(
                        'Locución a máxima intensidad, ideal para altavoces Bluetooth de la tienda. Desactívalo para una voz más suave (70%).',
                        style: TextStyle(fontSize: 11.5, color: p.textMuted, height: 1.35),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Switch(value: _settings.forceMaxVolume, onChanged: _onMaxVolumeChanged),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _tts.speakSample,
                style: OutlinedButton.styleFrom(
                  backgroundColor: p.surfaceMuted,
                  foregroundColor: p.text,
                  side: BorderSide(color: p.hairline, width: 1),
                  minimumSize: const Size(0, 46),
                ),
                icon: Icon(Icons.play_arrow_rounded, color: p.accent),
                label: Text(
                  'Escuchar ejemplo',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: p.text),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecurityCard() {
    final biometricOn = _settings.biometricEnabled;

    final p = context.ps;
    return Material(
      color: p.card,
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: p.isDark ? 0.45 : 0.16),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.featuredRadius,
        side: BorderSide(color: p.featuredBorder, width: 1),
      ),
      child: Column(
        children: [
          _SettingsTile(
            icon: Icons.storefront_outlined,
            title: 'Editar datos del comercio',
            subtitle: '${_settings.businessName} • ${_settings.businessType}',
            onTap: _openEditBusiness,
          ),
          Divider(height: 1, indent: 16, endIndent: 16, color: p.hairline),
          _SettingsTile(
            icon: Icons.pin_outlined,
            title: 'Cambiar PIN de seguridad',
            subtitle: 'Protegido con código de 4 dígitos',
            onTap: _openChangePin,
          ),
          Divider(height: 1, indent: 16, endIndent: 16, color: p.hairline),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
            child: Row(
              children: [
                Icon(Icons.fingerprint, color: biometricOn ? p.accent : p.textMuted, size: 22),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        biometricOn ? 'Desbloqueo biométrico activo' : 'Desbloqueo biométrico',
                        style: AppTextStyles.itemTitle.copyWith(color: p.text),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        biometricOn ? 'Sensor de huella Android vinculado' : 'Actívalo para vincular tu huella',
                        style: AppTextStyles.caption.copyWith(color: p.textMuted),
                      ),
                    ],
                  ),
                ),
                Switch(value: biometricOn, onChanged: _onBiometricToggle),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsTile({required this.icon, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    return Material(
      color: Colors.transparent,
      child: ListTile(
        onTap: onTap,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.featuredRadius),
        leading: Icon(icon, color: p.textMuted, size: 22),
        title: Text(title, style: AppTextStyles.itemTitle.copyWith(color: p.text)),
        subtitle: Text(subtitle, style: AppTextStyles.caption.copyWith(color: p.textMuted), overflow: TextOverflow.ellipsis),
        trailing: Icon(Icons.chevron_right, color: p.textMuted),
      ),
    );
  }
}

class _PlanStatusCard extends StatelessWidget {
  final bool isProActive;
  final VoidCallback onUpgradeTap;

  const _PlanStatusCard({required this.isProActive, required this.onUpgradeTap});

  @override
  Widget build(BuildContext context) {
    return GlassHeroCard(
      padding: AppSpacing.cardPadding,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isProActive ? Icons.workspace_premium : Icons.info_outline,
                          size: 16,
                          color: AppGradients.on,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          isProActive ? 'PaySpeaker PRO activo' : 'Plan Gratuito activo',
                          style: AppTextStyles.itemTitle.copyWith(color: AppGradients.on),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isProActive ? 'Anuncios de voz ilimitados las 24 horas' : '7 de 10 anuncios de voz usados hoy',
                      style: const TextStyle(fontSize: 12.5, color: AppGradients.onMuted),
                    ),
                  ],
                ),
              ),
              if (!isProActive)
                Material(
                  color: Colors.white.withValues(alpha: 0.90),
                  borderRadius: AppRadius.buttonRadius,
                  child: InkWell(
                    onTap: onUpgradeTap,
                    borderRadius: AppRadius.buttonRadius,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.bolt, size: 16, color: AppGradients.frostInk),
                          SizedBox(width: 4),
                          Text(
                            'Pasar a PRO',
                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: AppGradients.frostInk),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (!isProActive) ...[
            const SizedBox(height: AppSpacing.md),
            ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(10)),
              child: LinearProgressIndicator(
                value: 0.7,
                minHeight: 6,
                backgroundColor: Colors.white.withValues(alpha: 0.18),
                valueColor: const AlwaysStoppedAnimation<Color>(AppGradients.on),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Se renueva a las 00:00 hrs', style: TextStyle(fontSize: 11.5, color: AppGradients.onMuted)),
                Text(
                  '3 restantes',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppGradients.on),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
