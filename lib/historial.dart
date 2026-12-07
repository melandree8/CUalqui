import 'package:flutter/material.dart';

import 'models/payment.dart';
import 'services/payment_store.dart';
import 'services/tts_service.dart';
import 'theme/app_theme.dart';
import 'widgets/app_bottom_nav.dart';
import 'widgets/common_widgets.dart';

enum HistorialTab { dia, mes, anio }

class HistorialScreen extends StatefulWidget {
  const HistorialScreen({super.key});

  @override
  State<HistorialScreen> createState() => _HistorialScreenState();
}

class _HistorialScreenState extends State<HistorialScreen> {
  final _store = PaymentStore.instance;
  final _searchController = TextEditingController();
  String _searchQuery = '';
  HistorialTab _currentTab = HistorialTab.dia;
  DateTime _selectedDay = DateTime.now();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  DateTime get _monthCursor => DateTime(_selectedDay.year, _selectedDay.month);
  DateTime get _yearCursor => DateTime(_selectedDay.year);

  void _shiftDay(int days) => setState(() => _selectedDay = _selectedDay.add(Duration(days: days)));
  void _shiftMonth(int months) =>
      setState(() => _selectedDay = DateTime(_selectedDay.year, _selectedDay.month + months, 1));
  void _shiftYear(int years) => setState(() => _selectedDay = DateTime(_selectedDay.year + years, 1, 1));

  Future<void> _confirmDelete(PaymentItem payment) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar este pago'),
        content: Text('Se borrará el pago de ${payment.payerName} por S/ ${payment.amountLabel}.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: context.ps.danger),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (ok == true) await _store.remove(payment.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _store,
          builder: (context, _) => SingleChildScrollView(
            padding: AppSpacing.screenPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 18),
                _SegmentedPeriodTabs(
                  selectedTab: _currentTab,
                  onTabSelected: (tab) => setState(() => _currentTab = tab),
                ),
                const SizedBox(height: 16),
                if (_currentTab == HistorialTab.dia) _buildDayView(),
                if (_currentTab == HistorialTab.mes) _buildMonthView(),
                if (_currentTab == HistorialTab.anio) _buildYearView(),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNavBar(current: AppTab.historial),
    );
  }

  Widget _buildHeader() {
    final p = context.ps;
    if (_currentTab == HistorialTab.dia) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Historial de abonos',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: p.text, letterSpacing: -0.4),
          ),
          const SizedBox(height: 4),
          Text(
            'Los Yapes y Plin que PaySpeaker captura',
            style: TextStyle(fontSize: 13.5, color: p.textMuted),
          ),
        ],
      );
    }

    return Row(
      children: [
        IconButton(
          onPressed: () => setState(() => _currentTab = HistorialTab.dia),
          icon: Icon(Icons.arrow_back, color: p.text),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
        const SizedBox(width: 12),
        Text(
          'Historial de abonos',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: p.text),
        ),
      ],
    );
  }

  Widget _buildDayView() {
    final ofDay = _store.forDay(_selectedDay);
    final filtered = ofDay.where((p) => p.payerName.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
    final total = _store.totalOf(ofDay);
    final count = ofDay.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _PeriodNavigatorBox(
          title: DateLabels.longDate(_selectedDay),
          onPrev: () => _shiftDay(-1),
          onNext: () => _shiftDay(1),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _searchController,
          onChanged: (val) => setState(() => _searchQuery = val),
          style: TextStyle(fontSize: 14, color: context.ps.text),
          decoration: InputDecoration(
            hintText: 'Buscar por pagador...',
            hintStyle: TextStyle(color: context.ps.hint, fontSize: 13.5),
            prefixIcon: Icon(Icons.search_rounded, color: context.ps.textMuted, size: 22),
            filled: true,
            fillColor: context.ps.card,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
        const SizedBox(height: 16),
        _AccumulatedTotalCard(
          label: 'TOTAL DEL DÍA ACUMULADO',
          amount: DateLabels.money(total),
          subtitle: count == 0
              ? 'Sin operaciones este día'
              : '$count ${count == 1 ? 'operación guardada' : 'operaciones guardadas'}',
          icon: Icons.account_balance_wallet_outlined,
          showCheckIcon: count > 0,
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'TODAS LAS TRANSACCIONES ($count)',
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: context.ps.textMuted, letterSpacing: 0.4),
            ),
            Text(
              'MÉTODO / HORA',
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: context.ps.textMuted, letterSpacing: 0.4),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (filtered.isEmpty)
          const _EmptyHistoryNote()
        else
          ...filtered.map(
            (tx) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _DailyTransactionCard(
                payment: tx,
                onReplay: () => TtsService.instance.speakPayment(tx.payerName, tx.amount),
                onDelete: () => _confirmDelete(tx),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMonthView() {
    final ofMonth = _store.forMonth(_monthCursor);
    final total = _store.totalOf(ofMonth);
    final days = <int, List<PaymentItem>>{};
    for (final p in ofMonth) {
      days.putIfAbsent(p.createdAt.toLocal().day, () => []).add(p);
    }
    final dayKeys = days.keys.toList()..sort((a, b) => b.compareTo(a));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _PeriodNavigatorBox(
          title: DateLabels.monthYear(_monthCursor),
          onPrev: () => _shiftMonth(-1),
          onNext: () => _shiftMonth(1),
        ),
        const SizedBox(height: 16),
        _AccumulatedTotalCard(
          label: 'TOTAL DEL MES ACUMULADO',
          amount: DateLabels.money(total),
          subtitle: ofMonth.isEmpty
              ? 'Aún no hay pagos este mes'
              : '${ofMonth.length} operaciones confirmadas',
          icon: Icons.account_balance_wallet_outlined,
          showCheckIcon: ofMonth.isNotEmpty,
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'RESUMEN DIARIO DEL MES',
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: context.ps.textMuted, letterSpacing: 0.4),
            ),
            Text(
              'TOTAL / PAGOS',
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: context.ps.textMuted, letterSpacing: 0.4),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (dayKeys.isEmpty)
          const _EmptyHistoryNote()
        else
          ...dayKeys.map((dayNum) {
            final list = days[dayNum]!;
            final date = DateTime(_monthCursor.year, _monthCursor.month, dayNum);
            final methods = list.map((p) => p.method.label).toSet().join(', ');
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _MonthDaySummaryCard(
                dayShort: DateLabels.weekdaysShort[date.weekday - 1],
                dayNum: '$dayNum'.padLeft(2, '0'),
                title: DateLabels.longDate(date),
                subtitle: '${list.length} pagos • $methods',
                amount: DateLabels.money(_store.totalOf(list)),
                count: '${list.length} ${list.length == 1 ? 'pago' : 'pagos'}',
                highlight: DateLabels.sameDay(date, DateTime.now()),
                onTap: () => setState(() {
                  _selectedDay = date;
                  _currentTab = HistorialTab.dia;
                }),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildYearView() {
    final ofYear = _store.forYear(_yearCursor.year);
    final total = _store.totalOf(ofYear);
    final monthly = List<double>.generate(12, (i) {
      return _store.totalOf(ofYear.where((p) => p.createdAt.toLocal().month == i + 1));
    });
    final maxMonth = monthly.fold<double>(0, (m, v) => v > m ? v : m);
    final monthsWithData = [
      for (var i = 0; i < 12; i++)
        if (monthly[i] > 0) i,
    ].reversed;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _PeriodNavigatorBox(
          title: 'Año ${_yearCursor.year}',
          onPrev: () => _shiftYear(-1),
          onNext: () => _shiftYear(1),
        ),
        const SizedBox(height: 16),
        _AccumulatedTotalCard(
          label: 'TOTAL ANUAL ACUMULADO',
          amount: DateLabels.money(total),
          subtitle: ofYear.isEmpty
              ? 'Aún no hay pagos este año'
              : '${ofYear.length} operaciones confirmadas',
          icon: Icons.show_chart_rounded,
          showCheckIcon: ofYear.isNotEmpty,
        ),
        const SizedBox(height: 16),
        _YearlyBarChartCard(
          totals: monthly,
          maxTotal: maxMonth,
          year: _yearCursor.year,
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'MESES REGISTRADOS',
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: context.ps.textMuted, letterSpacing: 0.4),
            ),
            Text(
              'TOTAL RECAUDADO',
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: context.ps.textMuted, letterSpacing: 0.4),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (monthsWithData.isEmpty)
          const _EmptyHistoryNote()
        else
          ...monthsWithData.map((i) {
            final count = ofYear.where((p) => p.createdAt.toLocal().month == i + 1).length;
            final now = DateTime.now();
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _YearMonthSummaryCard(
                code: DateLabels.monthsShort[i],
                title: '${DateLabels.months[i][0].toUpperCase()}${DateLabels.months[i].substring(1)} ${_yearCursor.year}',
                subtitle: '$count ${count == 1 ? 'abono' : 'abonos'}',
                amount: DateLabels.money(monthly[i]),
                isCurrent: now.year == _yearCursor.year && now.month == i + 1,
                onTap: () => setState(() {
                  _selectedDay = DateTime(_yearCursor.year, i + 1, 1);
                  _currentTab = HistorialTab.mes;
                }),
              ),
            );
          }),
      ],
    );
  }
}

class _EmptyHistoryNote extends StatelessWidget {
  const _EmptyHistoryNote();

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 28),
      decoration: p.listCard(),
      child: Column(
        children: [
          const IconBadge(icon: Icons.graphic_eq_rounded, size: 52, iconSize: 24),
          const SizedBox(height: 12),
          Text(
            'Aún no hay pagos en este periodo. Cuando te yapear, aparecerán aquí.',
            style: AppTextStyles.bodySmall.copyWith(color: p.textMuted),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _SegmentedPeriodTabs extends StatelessWidget {
  final HistorialTab selectedTab;
  final ValueChanged<HistorialTab> onTabSelected;

  const _SegmentedPeriodTabs({required this.selectedTab, required this.onTabSelected});

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: p.surfaceMuted,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        children: [
          _buildTab(p, 'Por Día', HistorialTab.dia),
          _buildTab(p, 'Por Mes', HistorialTab.mes),
          _buildTab(p, 'Por Año', HistorialTab.anio),
        ],
      ),
    );
  }

  Widget _buildTab(AppPalette p, String label, HistorialTab tab) {
    final isSelected = selectedTab == tab;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTabSelected(tab),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: isSelected ? p.card : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? p.accent : p.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _PeriodNavigatorBox extends StatelessWidget {
  final String title;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  const _PeriodNavigatorBox({required this.title, required this.onPrev, required this.onNext});

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: p.listCard(),
      child: Row(
        children: [
          IconButton(onPressed: onPrev, icon: Icon(Icons.chevron_left, color: p.textMuted)),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.calendar_today_outlined, size: 17, color: p.accent),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    title,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold, color: p.text),
                  ),
                ),
              ],
            ),
          ),
          IconButton(onPressed: onNext, icon: Icon(Icons.chevron_right, color: p.textMuted)),
        ],
      ),
    );
  }
}

class _AccumulatedTotalCard extends StatelessWidget {
  final String label;
  final String amount;
  final String subtitle;
  final IconData icon;
  final bool showCheckIcon;

  const _AccumulatedTotalCard({
    required this.label,
    required this.amount,
    required this.subtitle,
    required this.icon,
    required this.showCheckIcon,
  });

  @override
  Widget build(BuildContext context) {
    return GlassHeroCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.overline.copyWith(color: AppGradients.onMuted, letterSpacing: 0.7)),
                const SizedBox(height: 6),
                Text(
                  'S/ $amount',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppGradients.on,
                    letterSpacing: -0.5,
                    shadows: [Shadow(color: Color(0x66000000), blurRadius: 10)],
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    if (showCheckIcon) ...[
                      const Icon(Icons.check_circle_outline, size: 15, color: AppGradients.on),
                      const SizedBox(width: 5),
                    ],
                    Expanded(child: Text(subtitle, style: const TextStyle(fontSize: 12.5, color: AppGradients.onMuted))),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: 48,
            height: 48,
            decoration: AppGradients.innerWell(),
            alignment: Alignment.center,
            child: Icon(icon, color: AppGradients.on, size: 24),
          ),
        ],
      ),
    );
  }
}

class _DailyTransactionCard extends StatelessWidget {
  final PaymentItem payment;
  final VoidCallback onReplay;
  final VoidCallback onDelete;

  const _DailyTransactionCard({required this.payment, required this.onReplay, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    return Dismissible(
      key: ValueKey(payment.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        onDelete();
        return false;
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 18),
        decoration: BoxDecoration(color: p.danger, borderRadius: AppRadius.cardRadius),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: Material(
        color: p.card,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.cardRadius,
          side: BorderSide(color: p.hairline, width: 1),
        ),
        child: InkWell(
          onTap: onReplay,
          borderRadius: AppRadius.cardRadius,
          child: Padding(
            padding: AppSpacing.tilePadding,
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
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        payment.payerName,
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: p.text),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${payment.method.label}  ·  ${payment.timeLabel}',
                        style: AppTextStyles.caption.copyWith(color: p.textMuted),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('+ S/ ${payment.amountLabel}', style: AppTextStyles.amount.copyWith(color: p.accent)),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(Icons.volume_up_rounded, size: 13, color: p.accent),
                        const SizedBox(width: 3),
                        Text('Escuchar', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: p.textMuted)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MonthDaySummaryCard extends StatelessWidget {
  final String dayShort;
  final String dayNum;
  final String title;
  final String subtitle;
  final String amount;
  final String count;
  final bool highlight;
  final VoidCallback onTap;

  const _MonthDaySummaryCard({
    required this.dayShort,
    required this.dayNum,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.count,
    required this.highlight,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    return Material(
      color: p.card,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.cardRadius,
        side: BorderSide(color: p.hairline, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.cardRadius,
        child: Padding(
          padding: AppSpacing.tilePadding,
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: highlight ? p.accentSoft : p.surfaceMuted,
                  shape: BoxShape.circle,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      dayShort,
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                        color: highlight ? p.accent : p.textMuted,
                      ),
                    ),
                    Text(
                      dayNum,
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: p.text),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold, color: p.text)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: TextStyle(fontSize: 12, color: p.textMuted)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('S/ $amount', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold, color: p.accent)),
                  const SizedBox(height: 2),
                  Text(count, style: TextStyle(fontSize: 11.5, color: p.textMuted)),
                ],
              ),
              const SizedBox(width: 6),
              Icon(Icons.chevron_right, size: 18, color: p.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _YearlyBarChartCard extends StatelessWidget {
  final List<double> totals;
  final double maxTotal;
  final int year;

  const _YearlyBarChartCard({required this.totals, required this.maxTotal, required this.year});

  @override
  Widget build(BuildContext context) {
    const months = ['E', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];
    final now = DateTime.now();
    final avg = totals.where((v) => v > 0).isEmpty
        ? 0.0
        : totals.where((v) => v > 0).reduce((a, b) => a + b) / totals.where((v) => v > 0).length;

    final p = context.ps;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: p.listCard(),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Evolución mensual de ingresos',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: p.text),
              ),
              Text(
                avg == 0 ? 'Sin datos' : 'Prom: S/ ${DateLabels.money(avg)}',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: p.accent),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 95,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(12, (i) {
                final isFuture = year > now.year || (year == now.year && i + 1 > now.month);
                final value = totals[i];
                final ratio = maxTotal == 0 ? 0.0 : value / maxTotal;
                final isStrong = value == maxTotal && value > 0;

                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      width: 16,
                      height: isFuture || value == 0 ? 18 : 18 + 54 * ratio,
                      decoration: BoxDecoration(
                        color: isFuture || value == 0
                            ? Colors.transparent
                            : (isStrong ? p.accent : p.accent.withValues(alpha: 0.45)),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(5)),
                        border: isFuture || value == 0 ? Border.all(color: p.hairline) : null,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      months[i],
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: isStrong ? FontWeight.bold : FontWeight.w500,
                        color: isStrong ? p.text : p.textMuted,
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _YearMonthSummaryCard extends StatelessWidget {
  final String code;
  final String title;
  final String subtitle;
  final String amount;
  final bool isCurrent;
  final VoidCallback onTap;

  const _YearMonthSummaryCard({
    required this.code,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.isCurrent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    return Material(
      color: p.card,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.cardRadius,
        side: BorderSide(color: isCurrent ? p.accent.withValues(alpha: 0.35) : p.hairline, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.cardRadius,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isCurrent ? p.accentSoft : p.surfaceMuted,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  code,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isCurrent ? p.accent : p.textMuted,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold, color: p.text)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: TextStyle(fontSize: 12, color: p.textMuted)),
                  ],
                ),
              ),
              Text('S/ $amount', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold, color: p.accent)),
              const SizedBox(width: 6),
              Icon(Icons.chevron_right, size: 18, color: p.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
