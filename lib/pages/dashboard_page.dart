import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../state/store.dart';
import '../state/role.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/stat_card.dart';
import '../widgets/status_chip.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  String _money(int n) {
    final s = n.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return '\u20A6${buf.toString()}';
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final visible = store.visibleJobs;
    final now = DateTime.now();
    final todayCount = visible
        .where((j) =>
            j.createdAt.year == now.year &&
            j.createdAt.month == now.month &&
            j.createdAt.day == now.day)
        .length;
    final overdue = visible
        .where((j) =>
            j.status == JobStatus.ready && now.difference(j.createdAt).inDays > 3)
        .toList();

    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth;
      final narrow = width < 640;
      final veryNarrow = width < 420;

      return SingleChildScrollView(
        padding: EdgeInsets.all(narrow ? 16 : 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (narrow) ...[
              const Text('Dashboard',
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4)),
              const SizedBox(height: 4),
              const Text('Overview of shop activity',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.verified_user_outlined,
                        size: 14, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text('Signed in as ${store.role.label}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary)),
                    ),
                  ],
                ),
              ),
            ] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Dashboard',
                            style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.4)),
                        SizedBox(height: 4),
                        Text('Overview of shop activity',
                            style: TextStyle(
                                color: AppColors.textSecondary, fontSize: 13)),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.verified_user_outlined,
                            size: 16, color: AppColors.primary),
                        const SizedBox(width: 6),
                        Text('Signed in as ${store.role.label}',
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary)),
                      ],
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 20),
            LayoutBuilder(builder: (context, c) {
              final cols = c.maxWidth > 1100
                  ? 4
                  : (c.maxWidth > 700 ? 3 : 2);
              const spacing = 12.0;
              final cardWidth =
                  (c.maxWidth - spacing * (cols - 1)) / cols;
              final cards = <Widget>[
                StatCard(
                  title: 'Received today',
                  value: '$todayCount',
                  icon: Icons.inbox_outlined,
                  color: AppColors.primary,
                  softColor: AppColors.primarySoft,
                ),
                StatCard(
                  title: 'Ready for collection',
                  value: '${store.countReady}',
                  icon: Icons.check_circle_outline,
                  color: AppColors.success,
                  softColor: AppColors.successSoft,
                ),
                StatCard(
                  title: 'Waiting approval',
                  value: '${store.countWaitingApproval}',
                  icon: Icons.hourglass_empty,
                  color: AppColors.warning,
                  softColor: AppColors.warningSoft,
                ),
                StatCard(
                  title: 'Waiting part',
                  value: '${store.countWaitingPart}',
                  icon: Icons.build_outlined,
                  color: AppColors.purple,
                  softColor: AppColors.purpleSoft,
                ),
                if (store.canSeeMoney)
                  StatCard(
                    title: 'Income today',
                    value: _money(store.incomeToday),
                    icon: Icons.payments_outlined,
                    color: AppColors.teal,
                    softColor: AppColors.tealSoft,
                  ),
                if (store.canSeeMoney)
                  StatCard(
                    title: 'Total income',
                    value: _money(store.incomeTotal),
                    icon: Icons.account_balance_outlined,
                    color: AppColors.primary,
                    softColor: AppColors.primarySoft,
                  ),
              ];
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: cards
                    .map((card) => SizedBox(width: cardWidth, child: card))
                    .toList(),
              );
            }),
            const SizedBox(height: 24),
            Row(
              children: [
                const Expanded(
                  child: Text('Recent jobs',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                      overflow: TextOverflow.ellipsis),
                ),
                TextButton(
                  onPressed: () => context.go('/jobs'),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: narrow ? 4 : 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!veryNarrow) const Text('View all'),
                      SizedBox(width: veryNarrow ? 0 : 4),
                      const Icon(Icons.arrow_forward, size: 14),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: visible.take(6).map((j) {
                  final c = store.customerOf(j.customerId);
                  return InkWell(
                    onTap: () => context.go('/jobs/${j.id}'),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: narrow ? 12 : 18, vertical: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: AppColors.primarySoft,
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: const Icon(Icons.phone_iphone,
                                size: 16, color: AppColors.primary),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${j.id}  \u2022  ${j.device}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13)),
                                const SizedBox(height: 2),
                                Text(
                                    '${c?.name ?? 'Unknown'}  \u2022  ${j.fault}',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 11)),
                                if (narrow) ...[
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      StatusChip(status: j.status),
                                      if (store.canSeeMoney)
                                        Text(_money(j.finalPrice),
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                                fontSize: 12)),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (!narrow) ...[
                            if (store.canSeeMoney)
                              Padding(
                                padding:
                                    const EdgeInsets.only(right: 12, top: 8),
                                child: Text(_money(j.finalPrice),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13)),
                              ),
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: StatusChip(status: j.status),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            if (overdue.isNotEmpty) ...[
              const SizedBox(height: 20),
              const Text('Needs attention',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.dangerSoft,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: AppColors.danger.withOpacity(0.25)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.warning_amber_rounded,
                            color: AppColors.danger, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                              '${overdue.length} device(s) ready but not collected for 3+ days',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.danger,
                                  fontSize: 13)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...overdue.map((j) => Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: InkWell(
                            onTap: () => context.go('/jobs/${j.id}'),
                            child: Text(
                                '\u2022 ${j.id} \u2014 ${j.device} (ready since ${j.createdAt.day}/${j.createdAt.month})',
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textPrimary)),
                          ),
                        )),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    });
  }
}
