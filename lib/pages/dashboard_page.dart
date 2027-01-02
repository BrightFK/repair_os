import 'package:animated_flip_counter/animated_flip_counter.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../state/store.dart';
import '../state/role.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/status_chip.dart';
import '../widgets/job_form_dialog.dart';

class _M {
  final String label, detail, prefix;
  final num value;
  final IconData icon;
  final Color color, soft;
  const _M(
      this.label, this.value, this.detail, this.icon, this.color, this.soft,
      {this.prefix = ''});
}

class _A {
  final Job job;
  final IconData icon;
  final Color color, soft;
  final String title, subtitle;
  const _A(
      this.job, this.icon, this.color, this.soft, this.title, this.subtitle);
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  static const _title = TextStyle(
      fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary);
  static const _sub = TextStyle(fontSize: 12, color: AppColors.textSecondary);
  static const _muted = TextStyle(fontSize: 11, color: AppColors.textMuted);

  String _money(int n) {
    final s = n.abs().toString();
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
      b.write(s[i]);
    }
    return '${n < 0 ? '-' : ''}\u20A6$b';
  }

  String _age(DateTime d) {
    final now = DateTime.now();
    final days = DateTime(now.year, now.month, now.day)
        .difference(DateTime(d.year, d.month, d.day))
        .inDays;
    if (days <= 0) return 'Today';
    if (days == 1) return 'Yesterday';
    return '${days}d ago';
  }

  int _count(List<Job> jobs, JobStatus s) =>
      jobs.where((j) => j.status == s).length;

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

  Widget _panel(String title, String subtitle, Widget child,
          {Widget? action}) =>
      Container(
        decoration: _card(),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 12, 12),
            child: Row(children: [
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(title, style: _title),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _sub),
                  ])),
              if (action != null) action,
            ]),
          ),
          const Divider(height: 1),
          child,
        ]),
      );

  Widget _empty(IconData icon, String title, String subtitle) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 28),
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
                                prefix: metrics[i].prefix,
                                thousandSeparator: ',',
                                duration: const Duration(milliseconds: 800),
                                curve: Curves.easeOut,
                                mainAxisAlignment: MainAxisAlignment.start,
                                textStyle: const TextStyle(
                                    fontSize: 26,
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

  Widget _jobRow(
      BuildContext context, AppStore store, Job j, bool narrow, int index) {
    final customer = store.customerOf(j.customerId)?.name ?? 'Unknown customer';
    final balance =
        store.canSeeMoney && j.balance > 0 && j.status != JobStatus.collected
            ? '${_money(j.balance)} left'
            : null;
    return InkWell(
      onTap: () => context.go('/jobs/${j.id}'),
      hoverColor: AppColors.primarySoft,
      child: Padding(
        padding:
            EdgeInsets.symmetric(horizontal: narrow ? 14 : 18, vertical: 13),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _iconBox(LucideIcons.smartphone, AppColors.primary,
              AppColors.primarySoft, 38),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Row(children: [
                  Flexible(
                      child: Text(j.device,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary))),
                  const SizedBox(width: 8),
                  Text(j.id,
                      style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMuted)),
                ]),
                const SizedBox(height: 3),
                Text('$customer \u2022 ${j.fault}',
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: _sub),
                const SizedBox(height: 7),
                Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      StatusChip(status: j.status, compact: true),
                      Text(_age(j.createdAt), style: _muted),
                      if (balance != null)
                        Text(balance,
                            style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.warning)),
                    ]),
              ])),
          if (store.canSeeMoney && !narrow) ...[
            const SizedBox(width: 12),
            Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(_money(j.finalPrice),
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary))),
          ],
          const Padding(
              padding: EdgeInsets.only(top: 8, left: 4),
              child: Icon(LucideIcons.chevronRight,
                  size: 18, color: AppColors.textMuted)),
        ]),
      ),
    )
        .animate(delay: (index * 60).ms)
        .fadeIn(duration: 300.ms)
        .slideX(begin: 0.04, end: 0, duration: 300.ms, curve: Curves.easeOut);
  }

  Widget _attentionRow(BuildContext context, _A a, int index) => InkWell(
        onTap: () => context.go('/jobs/${a.job.id}'),
        hoverColor: AppColors.primarySoft,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(children: [
            _iconBox(a.icon, a.color, a.soft, 34),
            const SizedBox(width: 11),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(a.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary)),
                  const SizedBox(height: 2),
                  Text(a.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _sub),
                ])),
            const Icon(LucideIcons.chevronRight,
                size: 18, color: AppColors.textMuted),
          ]),
        ),
      )
          .animate(delay: (index * 60).ms)
          .fadeIn(duration: 300.ms)
          .slideX(begin: 0.04, end: 0, duration: 300.ms, curve: Curves.easeOut);

  Widget _pipelineChart(List<Job> visible, bool narrow) {
    const statuses = [
      JobStatus.received,
      JobStatus.diagnosing,
      JobStatus.waitingApproval,
      JobStatus.repairing,
      JobStatus.waitingPart,
      JobStatus.ready,
    ];
    const labels = [
      'Received',
      'Diagnosing',
      'Approval',
      'Repairing',
      'Part',
      'Ready'
    ];
    final colors = [
      AppColors.primary,
      AppColors.purple,
      AppColors.warning,
      AppColors.teal,
      AppColors.danger,
      AppColors.success,
    ];
    final counts = [for (final s in statuses) _count(visible, s)];
    final maxCount = counts.fold<int>(0, (m, c) => c > m ? c : m);
    final maxY = (maxCount < 3 ? 4 : maxCount + 1).toDouble();
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 16, 18, 10),
      child: SizedBox(
        height: 196,
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            minY: 0,
            maxY: maxY,
            barTouchData: const BarTouchData(enabled: true),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: 1,
              getDrawingHorizontalLine: (value) =>
                  const FlLine(color: AppColors.border, strokeWidth: 1),
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              topTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 26,
                  interval: 1,
                  getTitlesWidget: (value, meta) {
                    if (value % 1 != 0) return const SizedBox.shrink();
                    return SideTitleWidget(
                      meta: meta,
                      child: Text('${value.toInt()}', style: _muted),
                    );
                  },
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 36,
                  interval: 1,
                  getTitlesWidget: (value, meta) {
                    final i = value.toInt();
                    if (i < 0 || i >= labels.length) {
                      return const SizedBox.shrink();
                    }
                    return SideTitleWidget(
                      meta: meta,
                      child: SizedBox(
                        width: 56,
                        child: Text(labels[i],
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary)),
                      ),
                    );
                  },
                ),
              ),
            ),
            barGroups: [
              for (int i = 0; i < statuses.length; i++)
                BarChartGroupData(x: i, barRods: [
                  BarChartRodData(
                    toY: counts[i].toDouble(),
                    color: counts[i] == 0 ? AppColors.border : colors[i],
                    width: narrow ? 15 : 20,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(6)),
                    backDrawRodData: BackgroundBarChartRodData(
                      show: true,
                      toY: maxY,
                      color: AppColors.bg,
                    ),
                  ),
                ]),
            ],
          ),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final visible = [...store.visibleJobs]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final active =
        visible.where((j) => j.status != JobStatus.collected).toList();
    final ready = _count(visible, JobStatus.ready);
    final approval = _count(visible, JobStatus.waitingApproval);
    final part = _count(visible, JobStatus.waitingPart);
    final inProgress = _count(visible, JobStatus.diagnosing) +
        _count(visible, JobStatus.repairing);
    final balanceDue =
        active.fold<int>(0, (sum, j) => sum + (j.balance > 0 ? j.balance : 0));
    final overdue = visible
        .where((j) =>
            j.status == JobStatus.ready &&
            DateTime.now().difference(j.createdAt).inDays > 3)
        .toList();

    final attention = <_A>[
      for (final j in overdue)
        _A(
            j,
            LucideIcons.clock,
            AppColors.danger,
            AppColors.dangerSoft,
            '${j.device} is still not collected',
            '${j.id} \u2022 Ready for collection, received ${_age(j.createdAt).toLowerCase()}'),
      for (final j
          in visible.where((j) => j.status == JobStatus.waitingApproval))
        _A(
            j,
            LucideIcons.hourglass,
            AppColors.warning,
            AppColors.warningSoft,
            '${j.device} needs customer approval',
            '${j.id} \u2022 ${store.canSeeMoney ? _money(j.finalPrice) : j.fault}'),
      for (final j in visible.where((j) => j.status == JobStatus.waitingPart))
        _A(
            j,
            LucideIcons.package,
            AppColors.purple,
            AppColors.purpleSoft,
            '${j.device} is waiting for a part',
            '${j.id} \u2022 ${j.partName ?? 'Part not named yet'}'),
    ];

    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth;
      final narrow = width < 640;
      final twoColumns = width >= 920;

      final metrics = <_M>[
        _M(
            store.role == AppRole.technician ? 'My active jobs' : 'Active jobs',
            active.length,
            '${_count(visible, JobStatus.received)} received \u2022 $inProgress in progress',
            LucideIcons.wrench,
            AppColors.primary,
            AppColors.primarySoft),
        _M(
            'Ready for collection',
            ready,
            overdue.isEmpty
                ? 'Nothing waiting too long'
                : '${overdue.length} waiting 3+ days',
            LucideIcons.check,
            AppColors.success,
            AppColors.successSoft),
        _M(
            'Waiting approval',
            approval,
            approval == 0 ? 'Nothing blocked here' : 'Customer decision needed',
            LucideIcons.hourglass,
            AppColors.warning,
            AppColors.warningSoft),
        if (store.canSeeMoney)
          _M(
              'Balance to collect',
              balanceDue,
              '${_money(store.incomeTotal)} collected so far',
              LucideIcons.wallet,
              AppColors.teal,
              AppColors.tealSoft,
              prefix: '\u20A6')
        else
          _M('Waiting part', part, part == 0 ? 'No part delays' : 'Part needed',
              LucideIcons.package, AppColors.purple, AppColors.purpleSoft),
      ];

      final recentPanel = _panel(
        'Recent jobs',
        'Newest first',
        visible.isEmpty
            ? _empty(LucideIcons.inbox, 'No jobs yet',
                'New repair jobs will appear here.')
            : Column(children: [
                for (int i = 0; i < visible.take(6).length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  _jobRow(context, store, visible[i], narrow, i),
                ],
              ]),
        action: TextButton(
          onPressed: () => context.go('/jobs'),
          child: const Row(mainAxisSize: MainAxisSize.min, children: [
            Text('View all'),
            SizedBox(width: 4),
            Icon(LucideIcons.arrowRight, size: 14),
          ]),
        ),
      );

      final sidePanels = Column(children: [
        _panel(
          'Needs attention',
          attention.isEmpty
              ? 'Nothing urgent right now'
              : '${attention.length} item${attention.length == 1 ? '' : 's'} to follow up',
          attention.isEmpty
              ? _empty(LucideIcons.checkCheck, 'All clear',
                  'No approval, part, or pickup delays.')
              : Column(children: [
                  for (int i = 0; i < attention.take(4).length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    _attentionRow(context, attention[i], i),
                  ],
                ]),
        ),
        const SizedBox(height: 16),
        _panel(
          'Job pipeline',
          'Where active work is sitting',
          _pipelineChart(visible, narrow),
        ),
      ]);

      final recentAnimated = recentPanel
          .animate(delay: 140.ms)
          .fadeIn(duration: 340.ms)
          .slideY(begin: 0.05, end: 0, duration: 340.ms, curve: Curves.easeOut);
      final sideAnimated = sidePanels
          .animate(delay: 200.ms)
          .fadeIn(duration: 340.ms)
          .slideY(begin: 0.05, end: 0, duration: 340.ms, curve: Curves.easeOut);

      void newJob() =>
          showDialog(context: context, builder: (_) => const JobFormDialog());

      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            narrow ? 16 : 28, narrow ? 16 : 24, narrow ? 16 : 28, 32),
        child: Center(
            child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    const Text('Shop overview',
                        style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                            color: AppColors.textPrimary)),
                    const SizedBox(height: 4),
                    Text(
                        '${active.length} active \u2022 $ready ready \u2022 $approval waiting for approval',
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.textSecondary)),
                  ])),
              if (store.role != AppRole.technician) ...[
                const SizedBox(width: 12),
                if (narrow)
                  IconButton.filled(
                      tooltip: 'New Job',
                      onPressed: newJob,
                      icon: const Icon(LucideIcons.plus, size: 20),
                      style: IconButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.all(12)))
                else
                  FilledButton.icon(
                      onPressed: newJob,
                      icon: const Icon(LucideIcons.plus, size: 18),
                      label: const Text('New Job')),
              ],
            ]).animate().fadeIn(duration: 300.ms).slideY(
                begin: 0.06, end: 0, duration: 300.ms, curve: Curves.easeOut),
            const SizedBox(height: 18),
            _metricStrip(metrics, narrow),
            const SizedBox(height: 16),
            if (twoColumns)
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(flex: 3, child: recentAnimated),
                const SizedBox(width: 16),
                Expanded(flex: 2, child: sideAnimated),
              ])
            else ...[
              recentAnimated,
              const SizedBox(height: 16),
              sideAnimated,
            ],
          ]),
        )),
      );
    });
  }
}
