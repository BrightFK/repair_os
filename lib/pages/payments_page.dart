import 'package:animated_flip_counter/animated_flip_counter.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../data/models.dart';
import '../state/store.dart';
import '../theme.dart';

class _M {
  final String label, detail;
  final num value;
  final IconData icon;
  final Color color, soft;
  const _M(
      this.label, this.value, this.detail, this.icon, this.color, this.soft);
}

class _MI {
  final String key, label;
  final IconData icon;
  final Color color, soft;
  const _MI(this.key, this.label, this.icon, this.color, this.soft);
}

class PaymentsPage extends StatefulWidget {
  const PaymentsPage({super.key});

  @override
  State<PaymentsPage> createState() => _PaymentsPageState();
}

class _PaymentsPageState extends State<PaymentsPage> {
  final _search = TextEditingController();
  String _query = '';
  String _method = 'all';

  static const _title = TextStyle(
      fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary);
  static const _sub = TextStyle(fontSize: 12, color: AppColors.textSecondary);
  static const _muted = TextStyle(fontSize: 11, color: AppColors.textMuted);

  static const _methods = [
    _MI('cash', 'Cash', LucideIcons.banknote, AppColors.success,
        AppColors.successSoft),
    _MI('transfer', 'Transfer', LucideIcons.arrowRightLeft, AppColors.primary,
        AppColors.primarySoft),
    _MI('pos', 'POS', LucideIcons.creditCard, AppColors.purple,
        AppColors.purpleSoft),
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String _money(int n) {
    final s = n.abs().toString();
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
      b.write(s[i]);
    }
    return '${n < 0 ? '-' : ''}\u20A6$b';
  }

  String _date(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  _MI _infoFor(String method) => _methods.firstWhere(
        (m) => m.key == method,
        orElse: () => const _MI('other', 'Other', LucideIcons.wallet,
            AppColors.teal, AppColors.tealSoft),
      );

  Job? _jobOf(AppStore store, String id) {
    try {
      return store.jobs.firstWhere((j) => j.id == id);
    } catch (_) {
      return null;
    }
  }

  BoxDecoration _card() => BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      );

  Widget _iconBox(IconData icon, Color color, Color soft, double size) =>
      Container(
        width: size,
        height: size,
        decoration:
            BoxDecoration(color: soft, borderRadius: BorderRadius.circular(9)),
        child: Icon(icon, size: size * 0.48, color: color),
      );

  Widget _panel(String title, String subtitle, Widget child) => Container(
        decoration: _card(),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: _title),
              const SizedBox(height: 2),
              Text(subtitle,
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: _sub),
            ]),
          ),
          const Divider(height: 1),
          child,
        ]),
      );

  Widget _empty(IconData icon, String title, String subtitle) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 32),
        child: Center(
            child: Column(children: [
          Icon(icon, size: 28, color: AppColors.textMuted),
          const SizedBox(height: 10),
          Text(title,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          Text(subtitle, textAlign: TextAlign.center, style: _sub),
        ])),
      );

  Widget _metricStrip(List<_M> metrics, bool narrow) => Container(
        decoration: _card(),
        child: LayoutBuilder(builder: (context, c) {
          final cols = c.maxWidth >= 760 ? 4 : 2;
          final w = c.maxWidth / cols;
          return Wrap(children: [
            for (int i = 0; i < metrics.length; i++)
              SizedBox(
                  width: w,
                  child: Container(
                    padding: EdgeInsets.all(narrow ? 14 : 18),
                    decoration: BoxDecoration(
                        border: Border(
                      right: BorderSide(
                          color: (i + 1) % cols == 0
                              ? Colors.transparent
                              : AppColors.border),
                      bottom: BorderSide(
                          color: i < metrics.length - cols
                              ? AppColors.border
                              : Colors.transparent),
                    )),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            _iconBox(metrics[i].icon, metrics[i].color,
                                metrics[i].soft, 30),
                            const SizedBox(width: 8),
                            Expanded(
                                child: Text(metrics[i].label.toUpperCase(),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.6,
                                        color: AppColors.textSecondary))),
                          ]),
                          const SizedBox(height: 12),
                          FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: AnimatedFlipCounter(
                                value: metrics[i].value,
                                prefix: '\u20A6',
                                thousandSeparator: ',',
                                duration: const Duration(milliseconds: 800),
                                curve: Curves.easeOut,
                                mainAxisAlignment: MainAxisAlignment.start,
                                textStyle: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.6,
                                    color: AppColors.textPrimary),
                              )),
                          const SizedBox(height: 3),
                          Text(metrics[i].detail,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: _sub),
                        ]),
                  ).animate(delay: (i * 70).ms).fadeIn(duration: 320.ms).slideY(
                      begin: 0.08,
                      end: 0,
                      duration: 320.ms,
                      curve: Curves.easeOut)),
          ]);
        }),
      )
          .animate(delay: 60.ms)
          .fadeIn(duration: 320.ms)
          .slideY(begin: 0.05, end: 0, duration: 320.ms, curve: Curves.easeOut);

  Widget _chip(String key, String label, IconData icon, int count) {
    final selected = _method == key;
    return InkWell(
      onTap: () => setState(() => _method = key),
      borderRadius: BorderRadius.circular(99),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
              color: selected ? AppColors.primary : AppColors.border),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon,
              size: 15,
              color: selected ? Colors.white : AppColors.textSecondary),
          const SizedBox(width: 6),
          Text(label,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : AppColors.textSecondary)),
          const SizedBox(width: 6),
          Text('$count',
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: selected ? Colors.white : AppColors.textMuted)),
        ]),
      ),
    );
  }

  Widget _row(AppStore store, Payment p, bool narrow, int index) {
    final info = _infoFor(p.method);
    final job = _jobOf(store, p.jobId);
    final customer = job == null
        ? 'Unknown customer'
        : (store.customerOf(job.customerId)?.name ?? 'Unknown customer');
    final device = job?.device ?? 'Unknown job';
    return InkWell(
      onTap: job == null ? null : () => context.go('/jobs/${job.id}'),
      hoverColor: AppColors.primarySoft,
      child: Padding(
        padding:
            EdgeInsets.symmetric(horizontal: narrow ? 14 : 18, vertical: 13),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _iconBox(info.icon, info.color, info.soft, 38),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(customer,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 3),
                Text('$device \u2022 ${p.jobId}',
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: _sub),
                const SizedBox(height: 7),
                Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                            color: info.soft,
                            borderRadius: BorderRadius.circular(99)),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(info.icon, size: 11, color: info.color),
                          const SizedBox(width: 4),
                          Text(info.label.toUpperCase(),
                              style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: info.color)),
                        ]),
                      ),
                      Text(_date(p.paidAt), style: _muted),
                    ]),
              ])),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(_money(p.amount),
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 3),
            Text(p.id, style: _muted),
          ]),
          const Padding(
              padding: EdgeInsets.only(top: 8, left: 4),
              child: Icon(LucideIcons.chevronRight,
                  size: 18, color: AppColors.textMuted)),
        ]),
      ),
    )
        .animate(delay: ((index > 8 ? 8 : index) * 50).ms)
        .fadeIn(duration: 300.ms)
        .slideX(begin: 0.04, end: 0, duration: 300.ms, curve: Curves.easeOut);
  }

  Widget _summary(List<Payment> payments, int total) {
    int amountFor(String key) => payments
        .where((p) => p.method == key)
        .fold<int>(0, (s, p) => s + p.amount);
    int countFor(String key) => payments.where((p) => p.method == key).length;
    int percent(int amount) => total == 0 ? 0 : (amount / total * 100).round();

    return _panel(
      'Collected by method',
      'Share of all money collected',
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
        child: Column(children: [
          SizedBox(
            height: 190,
            child: Stack(alignment: Alignment.center, children: [
              PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 58,
                  startDegreeOffset: -90,
                  sections: total == 0
                      ? [
                          PieChartSectionData(
                              value: 1,
                              color: AppColors.border,
                              radius: 34,
                              showTitle: false)
                        ]
                      : [
                          for (final m in _methods)
                            if (amountFor(m.key) > 0)
                              PieChartSectionData(
                                value: amountFor(m.key).toDouble(),
                                color: m.color,
                                radius: 34,
                                showTitle: false,
                              ),
                        ],
                ),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutCubic,
              ),
              IgnorePointer(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Text('TOTAL',
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7,
                        color: AppColors.textMuted)),
                const SizedBox(height: 3),
                Text(_money(total),
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary)),
              ])),
            ]),
          ),
          const SizedBox(height: 16),
          for (int i = 0; i < _methods.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 11),
              child: Row(children: [
                Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                        color: _methods[i].color, shape: BoxShape.circle)),
                const SizedBox(width: 10),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(_methods[i].label,
                          style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary)),
                      const SizedBox(height: 2),
                      Text(
                          '${countFor(_methods[i].key)} payments \u2022 ${percent(amountFor(_methods[i].key))}%',
                          style: _muted),
                    ])),
                Text(_money(amountFor(_methods[i].key)),
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary)),
              ]),
            ),
          ],
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();

    if (!store.canSeeMoney) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Center(
            child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: _panel(
              'Payments',
              'Money records',
              _empty(LucideIcons.lock, 'Payments are hidden',
                  'This role cannot see money records. Switch to Owner or Front Desk.')),
        )),
      );
    }

    final payments = [...store.payments]
      ..sort((a, b) => b.paidAt.compareTo(a.paidAt));
    final total = store.incomeTotal;
    int amountFor(String key) => payments
        .where((p) => p.method == key)
        .fold<int>(0, (s, p) => s + p.amount);
    int countFor(String key) => payments.where((p) => p.method == key).length;
    int percent(int amount) => total == 0 ? 0 : (amount / total * 100).round();

    final q = _query.trim().toLowerCase();
    final filtered = payments.where((p) {
      if (_method != 'all' && p.method != _method) return false;
      if (q.isEmpty) return true;
      final job = _jobOf(store, p.jobId);
      final customer =
          job == null ? '' : (store.customerOf(job.customerId)?.name ?? '');
      final haystack = [
        p.id,
        p.jobId,
        p.method,
        _infoFor(p.method).label,
        customer,
        job?.device ?? ''
      ].join(' ').toLowerCase();
      return haystack.contains(q);
    }).toList();
    final filteredTotal = filtered.fold<int>(0, (s, p) => s + p.amount);

    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth;
      final narrow = width < 640;
      final twoColumns = width >= 920;

      final metrics = <_M>[
        _M('Total collected', total, '${payments.length} transactions',
            LucideIcons.wallet, AppColors.teal, AppColors.tealSoft),
        for (final m in _methods)
          _M(
              m.label,
              amountFor(m.key),
              '${countFor(m.key)} payments \u2022 ${percent(amountFor(m.key))}%',
              m.icon,
              m.color,
              m.soft),
      ];

      final searchField = TextField(
        controller: _search,
        onChanged: (v) => setState(() => _query = v),
        style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: 'Search customer, device, job, or payment ID',
          hintStyle: const TextStyle(fontSize: 13, color: AppColors.textMuted),
          prefixIcon: const Icon(LucideIcons.search,
              size: 18, color: AppColors.textMuted),
          suffixIcon: _query.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear search',
                  onPressed: () => setState(() {
                    _search.clear();
                    _query = '';
                  }),
                  icon: const Icon(LucideIcons.x,
                      size: 17, color: AppColors.textMuted),
                ),
          filled: true,
          fillColor: AppColors.surface,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primary),
          ),
        ),
      );

      final chips = Wrap(spacing: 8, runSpacing: 8, children: [
        _chip('all', 'All', LucideIcons.receipt, payments.length),
        for (final m in _methods)
          _chip(m.key, m.label, m.icon, countFor(m.key)),
      ]);

      final listPanel = _panel(
        'Transactions',
        'Showing ${filtered.length} of ${payments.length} \u2022 ${_money(filteredTotal)}',
        filtered.isEmpty
            ? _empty(LucideIcons.search, 'No payments found',
                'Try another search or method filter.')
            : Column(children: [
                for (int i = 0; i < filtered.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  _row(store, filtered[i], narrow, i),
                ],
              ]),
      );

      final summaryPanel = _summary(payments, total);

      final listAnimated = listPanel
          .animate(delay: 180.ms)
          .fadeIn(duration: 340.ms)
          .slideY(begin: 0.05, end: 0, duration: 340.ms, curve: Curves.easeOut);
      final summaryAnimated = summaryPanel
          .animate(delay: 240.ms)
          .fadeIn(duration: 340.ms)
          .slideY(begin: 0.05, end: 0, duration: 340.ms, curve: Curves.easeOut);

      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            narrow ? 16 : 28, narrow ? 16 : 24, narrow ? 16 : 28, 32),
        child: Center(
            child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Payments',
                  style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 4),
              Text(
                  '${payments.length} transactions \u2022 ${_money(total)} collected',
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textSecondary)),
            ]).animate().fadeIn(duration: 300.ms).slideY(
                begin: 0.06, end: 0, duration: 300.ms, curve: Curves.easeOut),
            const SizedBox(height: 18),
            _metricStrip(metrics, narrow),
            const SizedBox(height: 16),
            if (width >= 860)
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: searchField),
                const SizedBox(width: 12),
                chips,
              ]).animate(delay: 120.ms).fadeIn(duration: 320.ms)
            else
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                searchField,
                const SizedBox(height: 12),
                chips,
              ]).animate(delay: 120.ms).fadeIn(duration: 320.ms),
            const SizedBox(height: 16),
            if (twoColumns)
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(flex: 3, child: listAnimated),
                const SizedBox(width: 16),
                Expanded(flex: 2, child: summaryAnimated),
              ])
            else ...[
              listAnimated,
              const SizedBox(height: 16),
              summaryAnimated,
            ],
          ]),
        )),
      );
    });
  }
}
