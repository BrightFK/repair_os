import 'dart:math';

import 'package:animated_flip_counter/animated_flip_counter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';

import '../data/models.dart';
import '../state/role.dart';
import '../state/store.dart';
import '../theme.dart';
import '../widgets/status_chip.dart';

class _MI {
  final String key, label;
  final IconData icon;
  final Color color, soft;
  const _MI(this.key, this.label, this.icon, this.color, this.soft);
}

class JobDetailPage extends StatefulWidget {
  final String jobId;
  const JobDetailPage({super.key, required this.jobId});

  @override
  State<JobDetailPage> createState() => _JobDetailPageState();
}

class _JobDetailPageState extends State<JobDetailPage> {
  bool _pinVisible = false;
  bool _advancing = false;
  bool _paying = false;
  String _payMethod = 'cash';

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

  void _toast(String title, ToastificationType type) {
    toastification.show(
      context: context,
      type: type,
      style: ToastificationStyle.flat,
      title: Text(title),
      autoCloseDuration: const Duration(seconds: 3),
    );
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

  Widget _panel(IconData icon, String title, String subtitle,
          List<Widget> children) =>
      Container(
        width: double.infinity,
        decoration: _card(),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Row(children: [
              _iconBox(icon, AppColors.primary, AppColors.primarySoft, 32),
              const SizedBox(width: 10),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary)),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _sub),
                  ])),
            ]),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: children),
          ),
        ]),
      );

  Widget _kv(String k, String v, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
              width: 104,
              child: Text(k,
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted))),
          Expanded(
              child: Text(v,
                  style: TextStyle(
                      fontSize: 13,
                      height: 1.35,
                      fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                      color: AppColors.textPrimary))),
        ]),
      );

  Widget _stepper(Job j) {
    const statuses = JobStatus.values;
    final current = statuses.indexOf(j.status);
    return _panel(
      LucideIcons.wrench,
      'Repair progress',
      j.status.next == null
          ? 'This job is completed'
          : 'Next step: ${j.status.next!.label}',
      [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (int i = 0; i < statuses.length; i++) ...[
              SizedBox(
                width: 88,
                child: Column(children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: i < current
                          ? AppColors.success
                          : i == current
                              ? AppColors.primary
                              : AppColors.surface,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: i < current
                            ? AppColors.success
                            : i == current
                                ? AppColors.primary
                                : AppColors.border,
                      ),
                    ),
                    child: Center(
                      child: i < current
                          ? const Icon(LucideIcons.check,
                              size: 15, color: Colors.white)
                          : Text('${i + 1}',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: i == current
                                      ? Colors.white
                                      : AppColors.textMuted)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(statuses[i].label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              i == current ? FontWeight.w800 : FontWeight.w600,
                          color: i == current
                              ? AppColors.textPrimary
                              : AppColors.textSecondary)),
                ]),
              ),
              if (i < statuses.length - 1)
                Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Container(
                      width: 24,
                      height: 2,
                      color:
                          i < current ? AppColors.success : AppColors.border),
                ),
            ],
          ]),
        ),
      ],
    );
  }

  Widget _methodChip(_MI m) {
    final selected = _payMethod == m.key;
    return InkWell(
      onTap: () => setState(() => _payMethod = m.key),
      borderRadius: BorderRadius.circular(99),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
              color: selected ? AppColors.primary : AppColors.border),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(m.icon,
              size: 14,
              color: selected ? Colors.white : AppColors.textSecondary),
          const SizedBox(width: 6),
          Text(m.label,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : AppColors.textSecondary)),
        ]),
      ),
    );
  }

  Widget _guard(IconData icon, String title, String subtitle) =>
      SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Center(
            child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: _panel(icon, title, subtitle, [
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => context.go('/jobs'),
                icon: const Icon(LucideIcons.arrowLeft, size: 16),
                label: const Text('Back to jobs'),
              ),
            ),
          ]),
        )),
      );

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
      return _guard(LucideIcons.search, 'Job not found',
          'This job may have been removed from the demo data.');
    }
    final j = job;

    if (store.role == AppRole.technician && j.assignedTo != store.currentTech) {
      return _guard(LucideIcons.lock, 'Not your job',
          'This job is assigned to another technician.');
    }

    final c = store.customerOf(j.customerId);
    final tech = store.techOf(j.assignedTo);
    final canAdvance =
        store.role != AppRole.technician || j.assignedTo == store.currentTech;
    final canViewPin = store.role == AppRole.owner ||
        (store.role == AppRole.technician && j.assignedTo == store.currentTech);
    final canCollectBalance = j.status.index >= JobStatus.repairing.index;
    final paidPercent =
        j.finalPrice == 0 ? 1.0 : (j.deposit / j.finalPrice).clamp(0.0, 1.0);
    final jobPayments = store.payments.where((p) => p.jobId == j.id).toList()
      ..sort((a, b) => b.paidAt.compareTo(a.paidAt));

    Future<void> moveTo(JobStatus target) async {
      if (_advancing) return;
      if (target == JobStatus.collected && j.balance > 0) {
        _toast('Collect the balance before marking collected',
            ToastificationType.warning);
        return;
      }
      setState(() => _advancing = true);
      try {
        await store.setStatus(j.id, target);
        if (!mounted) return;
        _toast(
            target == JobStatus.repairing && j.status == JobStatus.waitingPart
                ? 'Repair resumed'
                : 'Moved to ${target.label}',
            ToastificationType.success);
      } finally {
        if (mounted) setState(() => _advancing = false);
      }
    }

    Future<void> advance() async {
      final next = j.status.next;
      if (next == null) return;
      await moveTo(next);
    }

    Future<void> showUpdateJob() async {
      final priceController =
          TextEditingController(text: j.finalPrice.toString());
      final partController = TextEditingController(text: j.partName ?? '');
      final notesController = TextEditingController(text: j.notes);
      String? error;
      var saving = false;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              Future<void> save() async {
                if (saving) return;
                final price = store.canSeeMoney
                    ? int.tryParse(priceController.text.trim())
                    : j.finalPrice;
                if (price == null || price <= 0) {
                  setDialogState(() => error = 'Enter final price above 0');
                  return;
                }
                if (price < j.deposit) {
                  setDialogState(() => error =
                      'Final price cannot be less than deposit paid (${_money(j.deposit)})');
                  return;
                }
                setDialogState(() {
                  saving = true;
                  error = null;
                });
                await store.updateJobDetails(
                  j.id,
                  finalPrice: price,
                  partName: partController.text.trim().isEmpty
                      ? null
                      : partController.text.trim(),
                  notes: notesController.text.trim(),
                );
                if (dialogContext.mounted) Navigator.pop(dialogContext);
                if (mounted) _toast('Job updated', ToastificationType.success);
              }

              return AlertDialog(
                title: const Text('Update job'),
                content: SizedBox(
                  width: 420,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (store.canSeeMoney) ...[
                          TextField(
                            controller: priceController,
                            maxLength: 7,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly
                            ],
                            decoration: const InputDecoration(
                              labelText: 'Final price (\u20A6)',
                              prefixIcon: Icon(LucideIcons.banknote),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        TextField(
                          controller: partController,
                          maxLength: 60,
                          decoration: const InputDecoration(
                            labelText: 'Part needed / used',
                            hintText: 'e.g. iPhone 13 screen assembly',
                            prefixIcon: Icon(LucideIcons.package),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: notesController,
                          maxLength: 240,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Notes',
                            prefixIcon: Icon(LucideIcons.stickyNote),
                          ),
                        ),
                        if (error != null) ...[
                          const SizedBox(height: 10),
                          Text(error!,
                              style: const TextStyle(
                                  color: Colors.redAccent,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ],
                    ),
                  ),
                ),
                actions: [
                  TextButton.icon(
                    onPressed: () {
                      final demoRandom =
                          Random(DateTime.now().microsecondsSinceEpoch);
                      final demoFault = j.fault.toLowerCase();
                      final demoParts = demoFault.contains('screen') ||
                              demoFault.contains('touch') ||
                              demoFault.contains('display')
                          ? const [
                              'Replacement screen',
                              'Screen flex cable',
                              'Display connector',
                              'Touch digitizer'
                            ]
                          : demoFault.contains('charg') ||
                                  demoFault.contains('port')
                              ? const [
                                  'Charging port board',
                                  'USB-C charging port',
                                  'Charging flex cable',
                                  'Power IC'
                                ]
                              : demoFault.contains('battery') ||
                                      demoFault.contains('power') ||
                                      demoFault.contains('shuts down')
                                  ? const [
                                      'Replacement battery',
                                      'Battery connector',
                                      'Power flex cable',
                                      'Battery protection board'
                                    ]
                                  : demoFault.contains('speaker') ||
                                          demoFault.contains('sound') ||
                                          demoFault.contains('earpiece')
                                      ? const [
                                          'Earpiece speaker',
                                          'Loudspeaker module',
                                          'Speaker mesh kit',
                                          'Audio flex cable'
                                        ]
                                      : demoFault.contains('camera')
                                          ? const [
                                              'Rear camera module',
                                              'Camera lens glass',
                                              'Camera flex cable',
                                              'Camera lens glass kit'
                                            ]
                                          : demoFault.contains('face id') ||
                                                  demoFault
                                                      .contains('fingerprint')
                                              ? const [
                                                  'Face ID flex cable',
                                                  'Fingerprint sensor',
                                                  'Sensor flex cable',
                                                  'Front sensor module'
                                                ]
                                              : const [
                                                  'Main flex cable',
                                                  'Power button flex',
                                                  'SIM tray reader',
                                                  'Board connector'
                                                ];
                      var demoPart =
                          demoParts[demoRandom.nextInt(demoParts.length)];
                      while (demoPart == partController.text.trim()) {
                        demoPart =
                            demoParts[demoRandom.nextInt(demoParts.length)];
                      }
                      const demoNotes = [
                        'Diagnosis confirmed and customer approval recorded.',
                        'Bench test started. Old part kept for customer inspection.',
                        'Repair in progress. Final testing will cover charging, sound, and touch.',
                        'Part checked against device model before fitting.',
                        'Customer updated. Waiting for final quality check before collection.'
                      ];
                      var demoNote =
                          demoNotes[demoRandom.nextInt(demoNotes.length)];
                      if (j.status == JobStatus.waitingPart) {
                        demoNote = 'Waiting for part delivery. $demoNote';
                      }
                      demoNote = '$demoNote Part: $demoPart.';
                      while (demoNote == notesController.text.trim()) {
                        demoNote =
                            '${demoNotes[demoRandom.nextInt(demoNotes.length)]} Part: $demoPart.';
                      }
                      final demoBase = j.finalPrice > j.deposit + 5000
                          ? j.finalPrice
                          : j.deposit + 5000;
                      var demoPrice =
                          demoBase + (1 + demoRandom.nextInt(12)) * 500;
                      while (
                          demoPrice.toString() == priceController.text.trim()) {
                        demoPrice += 500;
                      }
                      priceController.text = demoPrice.toString();
                      partController.text = demoPart;
                      notesController.text = demoNote;
                    },
                    icon: const Icon(LucideIcons.zap, size: 16),
                    label: const Text('Fill demo'),
                  ),
                  TextButton(
                    onPressed:
                        saving ? null : () => Navigator.pop(dialogContext),
                    child: const Text('Cancel'),
                  ),
                  FilledButton.icon(
                    onPressed: saving ? null : save,
                    icon: saving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(LucideIcons.check, size: 16),
                    label: Text(saving ? 'Saving...' : 'Save update'),
                  ),
                ],
              );
            },
          );
        },
      );
      priceController.dispose();
      partController.dispose();
      notesController.dispose();
    }

    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth;
      final narrow = width < 640;
      final twoCol = width >= 920;

      final advanceButton = canAdvance && j.status.next != null
          ? FilledButton.icon(
              onPressed: _advancing ? null : advance,
              icon: _advancing
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(LucideIcons.arrowRight, size: 17),
              label: Text(_advancing
                  ? 'Working...'
                  : j.status == JobStatus.waitingPart
                      ? 'Resume Repairing'
                      : narrow
                          ? 'Advance'
                          : 'Advance to ${j.status.next!.label}'),
            )
          : null;

      final partButton = canAdvance && j.status == JobStatus.repairing
          ? OutlinedButton.icon(
              onPressed:
                  _advancing ? null : () => moveTo(JobStatus.waitingPart),
              icon: const Icon(LucideIcons.package, size: 16),
              label: const Text('Waiting Part'),
            )
          : null;

      final updateButton = canAdvance && j.status != JobStatus.collected
          ? OutlinedButton.icon(
              onPressed: _advancing ? null : showUpdateJob,
              icon: const Icon(LucideIcons.pencil, size: 16),
              label: const Text('Update'),
            )
          : null;

      final backButton = IconButton(
        tooltip: 'Back to jobs',
        onPressed: () => context.go('/jobs'),
        icon: const Icon(LucideIcons.arrowLeft, size: 19),
        style: IconButton.styleFrom(
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.textPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: AppColors.border),
          ),
        ),
      );

      final titleBlock =
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(j.device,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                fontSize: narrow ? 19 : 23,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: AppColors.textPrimary)),
        const SizedBox(height: 4),
        Text(
            '${j.id} \u2022 ${c?.name ?? 'Unknown customer'} \u2022 Received ${_date(j.createdAt)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style:
                const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
      ]);

      final left = Column(children: [
        _panel(LucideIcons.user, 'Customer', 'Who owns this device', [
          _kv('Name', c?.name ?? 'Unknown'),
          _kv('Phone', c?.phone ?? '\u2014'),
        ]),
        const SizedBox(height: 16),
        _panel(LucideIcons.smartphone, 'Device', 'Intake record', [
          _kv('Model', j.device),
          _kv('IMEI', j.imei.isEmpty ? '\u2014' : j.imei),
          _kv('Condition', j.condition.isEmpty ? '\u2014' : j.condition),
          _kv('Accessories', j.accessories.isEmpty ? '\u2014' : j.accessories),
        ]),
        const SizedBox(height: 16),
        _panel(LucideIcons.wrench, 'Fault', 'What the customer reported', [
          _kv('Reported', j.fault),
          _kv('Received', _date(j.createdAt)),
        ]),
      ]);

      final right = Column(children: [
        _panel(
            LucideIcons.userCheck, 'Assignment', 'Who is handling this job', [
          _kv('Technician', tech?.name ?? j.assignedTo),
          _kv('Part', j.partName ?? '\u2014'),
          _kv('Status', j.status.label, bold: true),
        ]),
        if (store.canSeeMoney) ...[
          const SizedBox(height: 16),
          _panel(
              LucideIcons.wallet, 'Payment', 'Estimate, deposit, and balance', [
            _kv('Estimated', _money(j.estimatedPrice)),
            _kv('Final', _money(j.finalPrice)),
            _kv('Deposit paid', _money(j.deposit)),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: paidPercent,
                minHeight: 8,
                backgroundColor: AppColors.border,
                color: AppColors.success,
              ),
            ),
            const SizedBox(height: 7),
            Text(
                '${_money(j.deposit)} of ${_money(j.finalPrice)} paid \u2022 ${(paidPercent * 100).round()}%',
                style: _muted),
            const Divider(height: 24),
            Row(children: [
              const Expanded(
                  child: Text('Balance',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary))),
              AnimatedFlipCounter(
                value: j.balance,
                prefix: '\u20A6',
                thousandSeparator: ',',
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOut,
                textStyle: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color:
                        j.balance > 0 ? AppColors.warning : AppColors.success),
              ),
            ]),
            if (j.balance > 0 && canCollectBalance) ...[
              const SizedBox(height: 14),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final m in _methods) _methodChip(m),
              ]),
            ],
            if (j.balance > 0 && !canCollectBalance) ...[
              const SizedBox(height: 12),
              const Row(children: [
                Icon(LucideIcons.lock, size: 14, color: AppColors.warning),
                SizedBox(width: 7),
                Expanded(
                    child: Text('Balance opens after customer approval.',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.warning))),
              ]),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: j.balance > 0 && canCollectBalance && !_paying
                    ? () async {
                        if (_paying) return;
                        setState(() => _paying = true);
                        try {
                          final bal = j.balance;
                          await store.markPaid(j.id, bal, _payMethod);
                          if (!mounted) return;
                          _toast('Balance marked as paid',
                              ToastificationType.success);
                        } finally {
                          if (mounted) setState(() => _paying = false);
                        }
                      }
                    : null,
                icon: _paying
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(
                        j.balance <= 0
                            ? LucideIcons.check
                            : canCollectBalance
                                ? LucideIcons.wallet
                                : LucideIcons.lock,
                        size: 17,
                      ),
                label: Text(_paying
                    ? 'Saving...'
                    : j.balance <= 0
                        ? 'Fully paid'
                        : canCollectBalance
                            ? 'Mark balance paid (${_money(j.balance)})'
                            : 'Waiting approval'),
              ),
            ),
          ]),
          const SizedBox(height: 16),
          _panel(LucideIcons.receipt, 'Payment history',
              '${jobPayments.length} recorded for this job', [
            if (jobPayments.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Center(
                    child: Column(children: [
                  Icon(LucideIcons.receipt,
                      size: 26, color: AppColors.textMuted),
                  SizedBox(height: 8),
                  Text('No payments recorded yet', style: _sub),
                ])),
              )
            else
              for (int i = 0; i < jobPayments.length; i++) ...[
                if (i > 0) const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(children: [
                    _iconBox(
                        _infoFor(jobPayments[i].method).icon,
                        _infoFor(jobPayments[i].method).color,
                        _infoFor(jobPayments[i].method).soft,
                        34),
                    const SizedBox(width: 11),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(_infoFor(jobPayments[i].method).label,
                              style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary)),
                          const SizedBox(height: 2),
                          Text(
                              '${jobPayments[i].id} \u2022 ${_date(jobPayments[i].paidAt)}',
                              style: _muted),
                        ])),
                    Text(_money(jobPayments[i].amount),
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary)),
                  ]),
                ),
              ],
          ]),
        ],
        const SizedBox(height: 16),
        _panel(LucideIcons.shieldCheck, 'Phone PIN',
            'Only owner and assigned technician', [
          if (canViewPin)
            Row(children: [
              Expanded(
                  child: Text(
                _pinVisible ? j.pin : '\u2022\u2022\u2022\u2022\u2022\u2022',
                style: const TextStyle(
                    fontSize: 18,
                    letterSpacing: 3,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary),
              )),
              TextButton.icon(
                onPressed: () => setState(() => _pinVisible = !_pinVisible),
                icon: Icon(_pinVisible ? LucideIcons.eyeOff : LucideIcons.eye,
                    size: 16),
                label: Text(_pinVisible ? 'Hide' : 'Reveal'),
              ),
            ])
          else
            const Row(children: [
              Icon(LucideIcons.lock, size: 16, color: AppColors.textMuted),
              SizedBox(width: 8),
              Expanded(
                  child: Text('Hidden for this role',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary))),
            ]),
        ]),
        const SizedBox(height: 16),
        _panel(LucideIcons.stickyNote, 'Notes', 'Extra job information', [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(j.notes.isEmpty ? 'No notes yet' : j.notes,
                style: const TextStyle(
                    fontSize: 13, height: 1.5, color: AppColors.textPrimary)),
          ),
        ]),
      ]);

      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            narrow ? 16 : 28, narrow ? 16 : 24, narrow ? 16 : 28, 32),
        child: Center(
            child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (narrow)
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  backButton,
                  const SizedBox(width: 12),
                  Expanded(child: titleBlock),
                ]),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusChip(status: j.status),
                    if (updateButton != null) updateButton,
                    if (partButton != null) partButton,
                    if (advanceButton != null) advanceButton,
                  ],
                ),
              ])
            else
              Row(children: [
                backButton,
                const SizedBox(width: 14),
                Expanded(child: titleBlock),
                const SizedBox(width: 12),
                StatusChip(status: j.status),
                if (updateButton != null) ...[
                  const SizedBox(width: 12),
                  updateButton,
                ],
                if (partButton != null) ...[
                  const SizedBox(width: 8),
                  partButton,
                ],
                if (advanceButton != null) ...[
                  const SizedBox(width: 8),
                  advanceButton,
                ],
              ]),
            const SizedBox(height: 18),
            _stepper(j).animate(delay: 60.ms).fadeIn(duration: 340.ms).slideY(
                begin: 0.05, end: 0, duration: 340.ms, curve: Curves.easeOut),
            const SizedBox(height: 16),
            if (twoCol)
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                    flex: 5,
                    child: left
                        .animate(delay: 120.ms)
                        .fadeIn(duration: 340.ms)
                        .slideY(
                            begin: 0.05,
                            end: 0,
                            duration: 340.ms,
                            curve: Curves.easeOut)),
                const SizedBox(width: 16),
                Expanded(
                    flex: 4,
                    child: right
                        .animate(delay: 180.ms)
                        .fadeIn(duration: 340.ms)
                        .slideY(
                            begin: 0.05,
                            end: 0,
                            duration: 340.ms,
                            curve: Curves.easeOut)),
              ])
            else ...[
              left.animate(delay: 120.ms).fadeIn(duration: 340.ms).slideY(
                  begin: 0.05, end: 0, duration: 340.ms, curve: Curves.easeOut),
              const SizedBox(height: 16),
              right.animate(delay: 180.ms).fadeIn(duration: 340.ms).slideY(
                  begin: 0.05, end: 0, duration: 340.ms, curve: Curves.easeOut),
            ],
          ]),
        )),
      );
    });
  }
}
