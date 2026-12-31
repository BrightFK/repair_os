import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/store.dart';
import '../theme.dart';

class PaymentsPage extends StatelessWidget {
  const PaymentsPage({super.key});

  String _money(int n) {
    final s = n.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return '\u20A6${buf.toString()}';
  }

  Color _methodColor(String m) {
    switch (m) {
      case 'cash':
        return AppColors.success;
      case 'transfer':
        return AppColors.primary;
      case 'pos':
        return AppColors.purple;
      default:
        return AppColors.textSecondary;
    }
  }

  Widget _methodBadge(String m) {
    final mc = _methodColor(m);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: mc.withOpacity(0.12), borderRadius: BorderRadius.circular(6)),
      child: Text(m.toUpperCase(), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: mc)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final payments = [...store.payments]..sort((a, b) => b.paidAt.compareTo(a.paidAt));

    return LayoutBuilder(builder: (context, constraints) {
      final narrow = constraints.maxWidth < 720;
      return Padding(
        padding: EdgeInsets.all(narrow ? 16 : 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (narrow) ...[
              const Text('Payments',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.4)),
              const SizedBox(height: 4),
              const Text('All recorded payment transactions',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Text('TOTAL',
                        style: TextStyle(
                            fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.6)),
                    const Spacer(),
                    Text(_money(store.incomeTotal), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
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
                        Text('Payments',
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.4)),
                        SizedBox(height: 4),
                        Text('All recorded payment transactions',
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('TOTAL',
                            style: TextStyle(
                                fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.6)),
                        Text(_money(store.incomeTotal), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 16),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: narrow
                    ? ListView.separated(
                        itemCount: payments.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, i) {
                          final p = payments[i];
                          return Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text('${p.id} \u2022 ${p.jobId}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                                    ),
                                    Text(_money(p.amount),
                                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    _methodBadge(p.method),
                                    const SizedBox(width: 8),
                                    Text('${p.paidAt.day}/${p.paidAt.month}/${p.paidAt.year}',
                                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      )
                    : Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                            decoration: const BoxDecoration(
                              color: AppColors.bg,
                              borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
                            ),
                            child: Row(
                              children: const [
                                SizedBox(
                                    width: 90,
                                    child: Text('PAYMENT',
                                        style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textMuted,
                                            letterSpacing: 0.6))),
                                SizedBox(
                                    width: 90,
                                    child: Text('JOB',
                                        style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textMuted,
                                            letterSpacing: 0.6))),
                                Expanded(
                                    child: Text('METHOD',
                                        style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textMuted,
                                            letterSpacing: 0.6))),
                                SizedBox(
                                    width: 90,
                                    child: Text('DATE',
                                        style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textMuted,
                                            letterSpacing: 0.6))),
                                SizedBox(
                                    width: 100,
                                    child: Text('AMOUNT',
                                        textAlign: TextAlign.right,
                                        style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textMuted,
                                            letterSpacing: 0.6))),
                              ],
                            ),
                          ),
                          Expanded(
                            child: ListView.separated(
                              itemCount: payments.length,
                              separatorBuilder: (_, __) => const Divider(height: 1),
                              itemBuilder: (context, i) {
                                final p = payments[i];
                                return Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                                  child: Row(
                                    children: [
                                      SizedBox(
                                          width: 90,
                                          child: Text(p.id,
                                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
                                      SizedBox(
                                          width: 90,
                                          child: Text(p.jobId,
                                              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary))),
                                      Expanded(child: Align(alignment: Alignment.centerLeft, child: _methodBadge(p.method))),
                                      SizedBox(
                                        width: 90,
                                        child: Text('${p.paidAt.day}/${p.paidAt.month}/${p.paidAt.year}',
                                            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                                      ),
                                      SizedBox(
                                        width: 100,
                                        child: Text(_money(p.amount),
                                            textAlign: TextAlign.right,
                                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
