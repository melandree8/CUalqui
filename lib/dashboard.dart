import 'package:flutter/material.dart';

import 'models/payment.dart';
import 'services/app_settings.dart';
import 'services/payment_capture_service.dart';
import 'services/payment_store.dart';
import 'services/tts_service.dart';
import 'theme/app_theme.dart';
import 'widgets/app_bottom_nav.dart';
import 'widgets/common_widgets.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with WidgetsBindingObserver {
  final _settings = AppSettings.instance;
  final _store = PaymentStore.instance;
  final _tts = TtsService.instance;
  bool _notificationAccess = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshAccess();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      PaymentCaptureService.instance.drainInbox();
      _store.reload();
      _refreshAccess();
    }
  }

  Future<void> _refreshAccess() async {
    final granted = await PaymentCaptureService.instance.isNotificationAccessGranted();
    if (mounted) setState(() => _notificationAccess = granted);
  }

  void _announcePayment(PaymentItem payment) => _tts.speakPayment(payment.payerName, payment.amount);

  Future<void> _onToggleLive(bool value) async {
    await _settings.setLiveServiceActive(value);
    await PaymentCaptureService.instance.syncSettings();
    if (!value) _tts.stop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([_settings, _store, _tts.isSpeaking]),
          builder: (context, _) {
            final recent = _store.payments.take(8).toList();
            final latest = _store.latest;

            return SingleChildScrollView(
              padding: AppSpacing.screenPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _BusinessHeader(
                    businessName: _settings.businessName.isEmpty ? 'Tu comercio' : _settings.businessName,
                    businessType: _settings.businessType,
                  ),
                  const SizedBox(height: 18),
                  if (!_notificationAccess) ...[
                    _NotificationAccessBanner(
                      onEnable: () => PaymentCaptureService.instance.openNotificationAccessSettings(),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  _LiveServiceCard(
                    isActive: _settings.liveServiceActive,
                    isSpeaking: _tts.isSpeaking.value,
                    speechRate: _settings.speechRate,
                    maxVolume: _settings.forceMaxVolume,
                    onToggle: _onToggleLive,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _DailySummaryCard(
                    totalAmount: _store.totalToday,
                    latestPayment: latest,
                    onRepeatLatest: latest == null ? null : () => _announcePayment(latest),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Últimos pagos recibidos',
                        style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: context.ps.text, letterSpacing: -0.2),
                      ),
                      GestureDetector(
                        onTap: () => navigateToTab(context, from: AppTab.inicio, to: AppTab.historial),
                        child: Text('Ver todos', style: AppTextStyles.link.copyWith(color: context.ps.accent)),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (recent.isEmpty)
                    const _EmptyPaymentsCard()
                  else
                    ...recent.map(
                      (payment) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _PaymentTileCard(payment: payment, onReplayTap: () => _announcePayment(payment)),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: const AppBottomNavBar(current: AppTab.inicio),
    );
  }
}

class _BusinessHeader extends StatelessWidget {
  final String businessName;
  final String businessType;

  const _BusinessHeader({required this.businessName, required this.businessType});

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    final isDark = AppSettings.instance.isDarkTheme;

    return Row(
      children: [
        const IconBadge(icon: Icons.storefront_rounded, size: 52, iconSize: 26),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                businessName,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: p.text, letterSpacing: -0.4),
              ),
              const SizedBox(height: 4),
              Text(businessType, style: AppTextStyles.caption.copyWith(color: p.textMuted)),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: p.accentSoft,
            borderRadius: AppRadius.pillRadius,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.workspace_premium, size: 14, color: p.accent),
              const SizedBox(width: 4),
              Text(
                'Gratis',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.accent),
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Tooltip(
          message: isDark ? 'Modo claro' : 'Modo oscuro',
          child: Material(
            color: p.surfaceMuted,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => AppSettings.instance.setDarkTheme(!isDark),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(
                  isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                  size: 20,
                  color: p.text,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LiveServiceCard extends StatelessWidget {
  final bool isActive;
  final bool isSpeaking;
  final double speechRate;
  final bool maxVolume;
  final ValueChanged<bool> onToggle;

  const _LiveServiceCard({
    required this.isActive,
    required this.isSpeaking,
    required this.speechRate,
    required this.maxVolume,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    final accent = isActive ? p.accent : p.textMuted;
    final rateLabel = speechRate == 1.0 ? '1.0x' : '${speechRate}x';
    final volumeLabel = maxVolume ? '100%' : '70%';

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
        padding: AppSpacing.featuredPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: p.surfaceMuted,
                          borderRadius: AppRadius.pillRadius,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _LiveDot(active: isActive),
                            const SizedBox(width: 6),
                            Text(
                              isActive ? 'EN VIVO' : 'PAUSADO',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: accent, letterSpacing: 0.6),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        isActive ? 'Escuchando tus Yapes' : 'Lectura pausada',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: p.text, letterSpacing: -0.3),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isActive ? 'Hablará aunque el teléfono esté bloqueado' : 'Activa el interruptor para anunciar pagos',
                        style: AppTextStyles.bodySmall.copyWith(color: p.textMuted),
                      ),
                    ],
                  ),
                ),
                Switch(value: isActive, onChanged: onToggle),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: p.innerWell(),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      gradient: isActive ? AppGradients.badge : null,
                      color: isActive ? null : p.hint,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isSpeaking ? Icons.graphic_eq_rounded : Icons.volume_up_rounded,
                      color: AppGradients.on,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isSpeaking
                              ? 'Anunciando pago...'
                              : (isActive ? 'Voz lista · $volumeLabel · $rateLabel' : 'Voz en espera'),
                          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: p.text),
                        ),
                        const SizedBox(height: 2),
                        Text('Captura el aviso, lo dice y lo guarda', style: AppTextStyles.caption.copyWith(color: p.textMuted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveDot extends StatefulWidget {
  final bool active;

  const _LiveDot({required this.active});

  @override
  State<_LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<_LiveDot> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void initState() {
    super.initState();
    if (widget.active) _controller.repeat();
  }

  @override
  void didUpdateWidget(covariant _LiveDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active) {
      _controller.repeat();
    } else {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    if (!widget.active) {
      return Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(shape: BoxShape.circle, color: p.hint),
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        return Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: p.accent.withValues(alpha: 0.45 + 0.55 * (1 - t)),
            boxShadow: [
              BoxShadow(
                color: p.accent.withValues(alpha: 0.35 * (1 - t)),
                blurRadius: 8 * t,
                spreadRadius: 1.5 * t,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DailySummaryCard extends StatelessWidget {
  final double totalAmount;
  final PaymentItem? latestPayment;
  final VoidCallback? onRepeatLatest;

  const _DailySummaryCard({
    required this.totalAmount,
    required this.latestPayment,
    required this.onRepeatLatest,
  });

  @override
  Widget build(BuildContext context) {
    return GlassHeroCard(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TOTAL RECAUDADO HOY',
                      style: AppTextStyles.overline.copyWith(color: AppGradients.onMuted, letterSpacing: 0.7),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'S/ ${totalAmount.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: AppGradients.on,
                          letterSpacing: -0.5,
                          shadows: [Shadow(color: Color(0x66000000), blurRadius: 10)],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Opacity(
                opacity: onRepeatLatest == null ? 0.45 : 1,
                child: Material(
                  color: Colors.white.withValues(alpha: 0.88),
                  borderRadius: AppRadius.buttonRadius,
                  child: InkWell(
                    onTap: onRepeatLatest,
                    borderRadius: AppRadius.buttonRadius,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      child: Column(
                        children: [
                          Icon(Icons.volume_up_rounded, size: 20, color: AppGradients.frostInk),
                          SizedBox(height: 2),
                          Text(
                            'Repetir',
                            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppGradients.frostInk),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 9),
            decoration: AppGradients.innerWell(),
            child: latestPayment == null
                ? const Row(
                    children: [
                      Icon(Icons.hearing, size: 16, color: AppGradients.on),
                      SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          'Esperando el próximo Yape o Plin de hoy.',
                          style: TextStyle(fontSize: 12.5, color: AppGradients.onMuted),
                        ),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(shape: BoxShape.circle, color: AppGradients.on),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: RichText(
                          overflow: TextOverflow.ellipsis,
                          text: TextSpan(
                            style: const TextStyle(fontSize: 12.5, color: AppGradients.onMuted),
                            children: [
                              const TextSpan(text: 'Último: '),
                              TextSpan(
                                text: latestPayment!.payerName,
                                style: const TextStyle(fontWeight: FontWeight.bold, color: AppGradients.on),
                              ),
                              TextSpan(text: ' (${latestPayment!.method.label})'),
                            ],
                          ),
                        ),
                      ),
                      Text(
                        'S/ ${latestPayment!.amountLabel}',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppGradients.on),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _PaymentTileCard extends StatelessWidget {
  final PaymentItem payment;
  final VoidCallback onReplayTap;

  const _PaymentTileCard({required this.payment, required this.onReplayTap});

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    return Material(
      color: p.card,
      elevation: 0,
      borderRadius: AppRadius.cardRadius,
      child: InkWell(
        onTap: onReplayTap,
        borderRadius: AppRadius.cardRadius,
        child: Ink(
          padding: AppSpacing.tilePadding,
          decoration: p.listCard(),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: payment.method.badgeBg, shape: BoxShape.circle),
                child: Text(
                  payment.method.code,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: payment.method.badgeText),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      payment.payerName,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: p.text),
                    ),
                    const SizedBox(height: 3),
                    Text('${payment.method.label}  ·  ${payment.timeLabel}', style: AppTextStyles.caption.copyWith(color: p.textMuted)),
                  ],
                ),
              ),
              Text('+ S/ ${payment.amountLabel}', style: AppTextStyles.amount.copyWith(color: p.accent)),
              const SizedBox(width: 4),
              Icon(Icons.volume_up_rounded, color: p.accent, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyPaymentsCard extends StatelessWidget {
  const _EmptyPaymentsCard();

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: p.listCard(),
      child: Column(
        children: [
          const IconBadge(icon: Icons.graphic_eq_rounded, size: 58, iconSize: 28),
          const SizedBox(height: 14),
          Text('Esperando tu próximo Yape', style: AppTextStyles.cardTitle.copyWith(color: p.text)),
          const SizedBox(height: 8),
          Text(
            'Cuando te yapear o te envíen un Plin, PaySpeaker lo dice en voz alta y lo guarda aquí.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall.copyWith(color: p.textMuted),
          ),
        ],
      ),
    );
  }
}

class _NotificationAccessBanner extends StatelessWidget {
  final VoidCallback onEnable;

  const _NotificationAccessBanner({required this.onEnable});

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    return Material(
      color: p.card,
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: p.isDark ? 0.45 : 0.16),
      surfaceTintColor: Colors.transparent,
      borderRadius: AppRadius.featuredRadius,
      child: Container(
        width: double.infinity,
        padding: AppSpacing.cardPadding,
        decoration: p.featuredCard(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Activa la lectura de avisos', style: AppTextStyles.itemTitle.copyWith(color: p.text)),
            const SizedBox(height: 4),
            Text(
              'Sin este permiso Android, PaySpeaker no puede oír cuando te yapearon.',
              style: AppTextStyles.bodySmall.copyWith(color: p.textMuted),
            ),
            const SizedBox(height: 10),
            GradientActionButton(
              label: 'Abrir ajustes de notificaciones',
              icon: Icons.notifications_active_outlined,
              onPressed: onEnable,
            ),
          ],
        ),
      ),
    );
  }
}
