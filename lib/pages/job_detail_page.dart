import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../state/store.dart';
import '../state/role.dart';
import '../widgets/status_chip.dart';
import '../data/models.dart';
import '../theme.dart';

class JobDetailPage extends StatefulWidget {
  final String jobId;
  const JobDetailPage({super.key, required this.jobId});

  @override
  State<JobDetailPage> createState() => _JobDetailPageState();
}

class _JobDetailPageState extends State<JobDetailPage> {
  bool _pinVisible = false;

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
    Job? job;
    for (final j in store.jobs) {
      if (j.id == widget.jobId) {
        job = j;
        break;
      }
    }
    if (job == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Job not found'),
            TextButton(onPressed: () => context.go('/jobs'), child: const Text('Back to jobs')),
          ],
        ),
      );
    }
    final j = job;
    final c = store.customerOf(j.customerId);
    final tech = store.techOf(j.assignedTo);
    final canAdvance = store.role != AppRole.technician || j.assignedTo == store.currentTech;

    return LayoutBuilder(builder: (context, constraints) {
      final narrow = constraints.maxWidth < 640;
      final twoCol = constraints.maxWidth > 900;

      final left = Column(
        children: [
          _panel('Customer', [
            _kv('Name', c?.name ?? 'Unknown'),
            _kv('Phone', c?.phone ?? '\u2014'),
          ]),
          const SizedBox(height: 12),
          _panel('Device', [
            _kv('Model', j.device),
            _kv('IMEI', j.imei),
            _kv('Condition', j.condition),
            _kv('Accessories', j.accessories),
          ]),
          const SizedBox(height: 12),
          _panel('Fault', [
            _kv('Reported', j.fault),
          ]),
        ],
      );

      final right = Column(
        children: [
          _panel('Assignment', [
            _kv('Technician', tech?.name ?? j.assignedTo),
            _kv('Part', j.partName ?? '\u2014'),
          ]),
          const SizedBox(height: 12),
          if (store.canSeeMoney)
            _panel('Payment', [
              _kv('Estimated', _money(j.estimatedPrice)),
              _kv('Final', _money(j.finalPrice)),
              _kv('Deposit paid', _money(j.deposit)),
              const Divider(height: 20),
              _kv('Balance', _money(j.balance), bold: true),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonalIcon(
                  onPressed: j.balance <= 0
                      ? null
                      : () async {
                          final bal = j.balance;
                          await store.markPaid(j.id, bal, 'cash');
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Balance marked as paid')),
                            );
                          }
                        },
                  icon: const Icon(Icons.payments_outlined, size: 18),
                  label: Text(j.balance <= 0 ? 'Fully paid' : 'Mark balance paid (${_money(j.balance)})'),
                ),
              ),
            ]),
          const SizedBox(height: 12),
          _panel('Phone PIN', [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _pinVisible ? j.pin : '\u2022\u2022\u2022\u2022\u2022\u2022',
                    style: const TextStyle(
                        fontSize: 18, letterSpacing: 3, fontFamily: 'monospace', fontWeight: FontWeight.w600),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => setState(() => _pinVisible = !_pinVisible),
                  icon: Icon(_pinVisible ? Icons.visibility_off : Icons.visibility, size: 16),
                  label: Text(_pinVisible ? 'Hide' : 'Reveal'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text('Only owner & assigned technician may view',
                style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
          ]),
          const SizedBox(height: 12),
          _panel('Notes', [
            Text(j.notes.isEmpty ? 'No notes yet' : j.notes,
                style: const TextStyle(fontSize: 13, height: 1.5)),
          ]),
        ],
      );

      return SingleChildScrollView(
        padding: EdgeInsets.all(narrow ? 16 : 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (narrow) ...[
              Row(
                children: [
                  IconButton(
                    onPressed: () => context.go('/jobs'),
                    icon: const Icon(Icons.arrow_back, size: 20),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: const BorderSide(color: AppColors.border),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${j.id}  \u2022  ${j.device}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: -0.3)),
                        const SizedBox(height: 2),
                        Text('Received ${j.createdAt.day}/${j.createdAt.month}/${j.createdAt.year}',
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  StatusChip(status: j.status),
                  const Spacer(),
                  if (canAdvance && j.status.next != null)
                    FilledButton.icon(
                      onPressed: () async {
                        final nextLabel = j.status.next!.label;
                        await store.advanceStatus(j.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context)
                              .showSnackBar(SnackBar(content: Text('Moved to $nextLabel')));
                        }
                      },
                      icon: const Icon(Icons.arrow_forward, size: 16),
                      label: Text('Advance', style: const TextStyle(fontSize: 13)),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                    ),
                ],
              ),
            ] else
              Row(
                children: [
                  IconButton(
                    onPressed: () => context.go('/jobs'),
                    icon: const Icon(Icons.arrow_back, size: 20),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: const BorderSide(color: AppColors.border),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${j.id}  \u2022  ${j.device}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.3)),
                        const SizedBox(height: 4),
                        Text('Received ${j.createdAt.day}/${j.createdAt.month}/${j.createdAt.year}',
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  StatusChip(status: j.status),
                  const SizedBox(width: 12),
                  if (canAdvance && j.status.next != null)
                    FilledButton.icon(
                      onPressed: () async {
                        final nextLabel = j.status.next!.label;
                        await store.advanceStatus(j.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context)
                              .showSnackBar(SnackBar(content: Text('Moved to $nextLabel')));
                        }
                      },
                      icon: const Icon(Icons.arrow_forward, size: 18),
                      label: Text('Advance to ${j.status.next!.label}'),
                    ),
                ],
              ),
            const SizedBox(height: 16),
            if (twoCol)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 5, child: left),
                  const SizedBox(width: 16),
                  Expanded(flex: 4, child: right),
                ],
              )
            else
              Column(children: [left, const SizedBox(height: 12), right]),
          ],
        ),
      );
    });
  }

  Widget _panel(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.textPrimary)),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _kv(String k, String v, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
              width: 90,
              child: Text(k,
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.w500))),
          Expanded(
            child: Text(v, style: TextStyle(fontSize: 13, fontWeight: bold ? FontWeight.w700 : FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}
