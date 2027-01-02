import 'package:animated_flip_counter/animated_flip_counter.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../data/models.dart';
import '../state/role.dart';
import '../state/store.dart';
import '../theme.dart';

const _teal = Color(0xFF2DD4BF);
const _purple = Color(0xFFA78BFA);

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});
  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  final _confetti =
      ConfettiController(duration: const Duration(milliseconds: 900));
  int _index = 0;

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  Future<void> _enter(String path, {AppRole? role}) async {
    if (role != null) context.read<AppStore>().setRole(role);
    _confetti.play();
    await Future<void>.delayed(const Duration(milliseconds: 620));
    if (!mounted) return;
    context.go(path);
  }

  String _money(int value) {
    final raw = '$value';
    final buffer = StringBuffer();
    for (var i = 0; i < raw.length; i++) {
      final fromEnd = raw.length - i;
      buffer.write(raw[i]);
      if (fromEnd > 1 && fromEnd % 3 == 1) buffer.write(',');
    }
    return '₦$buffer';
  }

  Color _statusColor(JobStatus status) => switch (status) {
        JobStatus.received => AppColors.primary,
        JobStatus.diagnosing => _purple,
        JobStatus.waitingApproval => AppColors.warning,
        JobStatus.repairing => _teal,
        JobStatus.waitingPart => AppColors.danger,
        JobStatus.ready => AppColors.success,
        JobStatus.collected => AppColors.textMuted,
      };

  TextStyle _ts(double size, FontWeight weight, Color color,
          {double? height, double? spacing}) =>
      TextStyle(
          fontSize: size,
          fontWeight: weight,
          color: color,
          height: height,
          letterSpacing: spacing);

  BoxDecoration _glass({double radius = 22}) => BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.9)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.22),
              blurRadius: 28,
              offset: const Offset(0, 16))
        ],
      );

  Widget _pill(String text, IconData icon, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 7),
          Text(text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _ts(12.5, FontWeight.w800, color)),
        ]),
      );

  Widget _stat(String label, num value, IconData icon, Color color,
          {String prefix = ''}) =>
      Container(
        padding: const EdgeInsets.all(14),
        decoration: _glass(radius: 18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: AnimatedFlipCounter(
              value: value,
              prefix: prefix,
              thousandSeparator: ',',
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOut,
              textStyle: _ts(24, FontWeight.w900, AppColors.textPrimary,
                  spacing: -0.6),
            ),
          ),
          const SizedBox(height: 3),
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _ts(11.5, FontWeight.w700, AppColors.textMuted)),
        ]),
      );

  Widget _shell(String title, String subtitle, Widget child) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.surface.withValues(alpha: 0.96),
              AppColors.bg.withValues(alpha: 0.96)
            ],
          ),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _ts(17, FontWeight.w900, AppColors.textPrimary)),
                    const SizedBox(height: 3),
                    Text(subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _ts(12, FontWeight.w500, AppColors.textMuted)),
                  ]),
            ),
            _pill('Live demo', LucideIcons.checkCheck, AppColors.success),
          ]),
          const SizedBox(height: 18),
          Expanded(child: child),
        ]),
      );

  Widget _dashboard(AppStore store, int active, int ready) {
    final bars = <(double, Color)>[
      (54, AppColors.primary),
      (86, _teal),
      (68, _purple),
      (112, AppColors.success),
      (92, AppColors.primary),
      (128, AppColors.warning),
      (104, _teal),
    ];
    return _shell(
      'Dashboard',
      'Today at FixPoint Phone Repairs',
      Column(children: [
        Row(children: [
          Expanded(
              child: _stat('Active jobs', active, LucideIcons.clipboardList,
                  AppColors.primary)),
          const SizedBox(width: 10),
          Expanded(
              child: _stat(
                  'Ready', ready, LucideIcons.checkCheck, AppColors.success)),
          const SizedBox(width: 10),
          Expanded(
              child: _stat(
                  'Collected', store.incomeTotal, LucideIcons.wallet, _teal,
                  prefix: '₦')),
        ]),
        const SizedBox(height: 18),
        Expanded(
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            decoration: BoxDecoration(
              color: AppColors.bg.withValues(alpha: 0.62),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Collections this week',
                  style: _ts(12.5, FontWeight.w800, AppColors.textSecondary)),
              const Spacer(),
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                for (var i = 0; i < bars.length; i++) ...[
                  Expanded(
                    child: Container(
                      height: bars[i].$1,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            bars[i].$2.withValues(alpha: 0.45),
                            bars[i].$2
                          ],
                        ),
                        borderRadius: BorderRadius.circular(9),
                      ),
                    )
                        .animate(delay: (i * 70).ms)
                        .fadeIn(duration: 420.ms)
                        .slideY(begin: 0.18, end: 0, duration: 420.ms),
                  ),
                  if (i != bars.length - 1) const SizedBox(width: 9),
                ],
              ]),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _jobRow(String device, String customer, String status, Color color) =>
      Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: AppColors.bg.withValues(alpha: 0.66),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
                color: color.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12)),
            child: Icon(LucideIcons.smartphone, size: 18, color: color),
          ),
          const SizedBox(width: 11),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(device,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _ts(13.5, FontWeight.w800, AppColors.textPrimary)),
              const SizedBox(height: 2),
              Text(customer,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _ts(11.5, FontWeight.w500, AppColors.textMuted)),
            ]),
          ),
          const SizedBox(width: 8),
          Flexible(
              child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _pill(status, LucideIcons.clock, color))),
        ]),
      );

  Widget _jobs(AppStore store) {
    final jobs = store.jobs.take(4).toList();
    final rows = jobs.isEmpty
        ? <Widget>[
            _jobRow('iPhone 13', 'Adaeze Okafor', 'Repairing', _teal),
            _jobRow('【entity-Samsung¦canonical_name=Samsung】 A54',
                'Tunde Bello', 'Ready', AppColors.success),
            _jobRow('【entity-Tecno¦canonical_name=Tecno】 Camon 30',
                'Chiamaka Eze', 'Waiting Part', AppColors.danger),
          ]
        : <Widget>[
            for (var i = 0; i < jobs.length; i++)
              _jobRow(
                jobs[i].device,
                store.customerOf(jobs[i].customerId)?.name ?? 'Customer',
                jobs[i].status.label,
                _statusColor(jobs[i].status),
              )
                  .animate(delay: (i * 80).ms)
                  .fadeIn(duration: 380.ms)
                  .slideX(begin: 0.05, end: 0, duration: 380.ms),
          ];
    return _shell(
      'Repair jobs',
      'Every phone, fault, part, and balance in one place',
      Column(children: [
        for (var i = 0; i < rows.length; i++) ...[
          rows[i],
          if (i != rows.length - 1) const SizedBox(height: 10),
        ],
      ]),
    );
  }

  Widget _method(String label, int amount, IconData icon, Color color) =>
      Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: AppColors.bg.withValues(alpha: 0.66),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 11),
          Expanded(
              child: Text(label,
                  style: _ts(13, FontWeight.w800, AppColors.textSecondary))),
          Text(_money(amount),
              style: _ts(14, FontWeight.w900, AppColors.textPrimary)),
        ]),
      );

  Widget _payments(AppStore store) {
    int amountFor(String method) => store.payments
        .where((p) => p.method == method)
        .fold(0, (sum, p) => sum + p.amount);
    return _shell(
      'Payments',
      'Deposits and balances, separated by method',
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Total collected',
            style: _ts(12, FontWeight.w800, AppColors.textMuted)),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: AnimatedFlipCounter(
            value: store.incomeTotal,
            prefix: '₦',
            thousandSeparator: ',',
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOut,
            textStyle:
                _ts(34, FontWeight.w900, AppColors.textPrimary, spacing: -0.8),
          ),
        ),
        const SizedBox(height: 16),
        _method(
            'Cash', amountFor('cash'), LucideIcons.banknote, AppColors.success),
        const SizedBox(height: 10),
        _method('Transfer', amountFor('transfer'), LucideIcons.arrowRightLeft,
            AppColors.primary),
        const SizedBox(height: 10),
        _method('POS', amountFor('pos'), LucideIcons.creditCard, _purple),
      ]),
    );
  }

  Widget _section(String eyebrow, String title, String body) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(eyebrow.toUpperCase(),
            style: _ts(11, FontWeight.w900, AppColors.primary, spacing: 1.4)),
        const SizedBox(height: 8),
        Text(title,
            style: _ts(30, FontWeight.w900, AppColors.textPrimary,
                height: 1.12, spacing: -0.7)),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Text(body,
              style: _ts(14.5, FontWeight.w500, AppColors.textSecondary,
                  height: 1.55)),
        ),
      ]);

  Widget _featureCard(_Feature feature) => Container(
        padding: const EdgeInsets.all(18),
        decoration: _glass(radius: 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
                color: feature.color.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(13)),
            child: Icon(feature.icon, size: 20, color: feature.color),
          ),
          const SizedBox(height: 14),
          Text(feature.title,
              style: _ts(15.5, FontWeight.w900, AppColors.textPrimary)),
          const SizedBox(height: 7),
          Text(feature.body,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: _ts(13, FontWeight.w500, AppColors.textSecondary,
                  height: 1.5)),
        ]),
      );

  Widget _roleCard(
          AppRole role, IconData icon, Color color, String body, String path) =>
      InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => _enter(path, role: role),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: _glass(radius: 22),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(14)),
                child: Icon(icon, size: 22, color: color),
              ),
              const Spacer(),
              const Icon(LucideIcons.arrowRight,
                  size: 18, color: AppColors.textMuted),
            ]),
            const SizedBox(height: 16),
            Text(role.label,
                style: _ts(18, FontWeight.w900, AppColors.textPrimary)),
            const SizedBox(height: 7),
            Text(body,
                style: _ts(13.5, FontWeight.w500, AppColors.textSecondary,
                    height: 1.55)),
            const SizedBox(height: 16),
            Text('Enter as ${role.label}',
                style: _ts(13, FontWeight.w900, color)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final width = MediaQuery.sizeOf(context).width;
    final desktop = width >= 1024;
    final tablet = width >= 700;
    final pad = desktop ? 40.0 : (tablet ? 28.0 : 16.0);
    final headline = desktop ? 62.0 : (tablet ? 52.0 : 40.0);
    final active = store.loaded
        ? store.jobs.where((j) => j.status != JobStatus.collected).length
        : 12;
    final ready = store.loaded ? store.countReady : 3;
    final collected = store.loaded ? store.incomeTotal : 486500;

    TextStyle hs(Color color) =>
        _ts(headline, FontWeight.w900, color, height: 1.02, spacing: -1.6);

    final features = <_Feature>[
      const _Feature(
          LucideIcons.clipboardCheck,
          'Clean intake',
          'Customer, device, IMEI, fault, condition, accessories, PIN, estimate, deposit, and technician assignment.',
          AppColors.primary),
      const _Feature(
          LucideIcons.shieldCheck,
          'Approval control',
          'Diagnosis and final price stay clear before repair work continues.',
          AppColors.warning),
      const _Feature(
          LucideIcons.package,
          'Parts tracking',
          'Waiting Part is a real workflow state, not a forgotten note in a book.',
          AppColors.danger),
      const _Feature(
          LucideIcons.wallet,
          'Money clarity',
          'Deposits and balances by cash, transfer, or POS, with payment history per job.',
          AppColors.success),
      const _Feature(
          LucideIcons.lock,
          'PIN privacy',
          'Phone PINs are only shown to the owner and assigned technician.',
          _purple),
      const _Feature(
          LucideIcons.userCheck,
          'Role views',
          'Owner, front desk, and technician each see only what their work needs.',
          _teal),
    ];

    final steps = <(IconData, String, String, Color)>[
      (LucideIcons.inbox, 'Received', 'Phone checked in', AppColors.primary),
      (LucideIcons.search, 'Diagnosing', 'Fault confirmed', _purple),
      (
        LucideIcons.shieldCheck,
        'Approval',
        'Price accepted',
        AppColors.warning
      ),
      (LucideIcons.wrench, 'Repairing', 'Work in progress', _teal),
      (
        LucideIcons.package,
        'Waiting Part',
        'Part on the way',
        AppColors.danger
      ),
      (
        LucideIcons.checkCheck,
        'Ready',
        'Balance and collect',
        AppColors.success
      ),
    ];

    final roles = <Widget>[
      _roleCard(
          AppRole.owner,
          LucideIcons.crown,
          _purple,
          'Full control: jobs, money, payments, PINs, and the whole shop picture.',
          '/dashboard'),
      _roleCard(
          AppRole.frontDesk,
          LucideIcons.headset,
          _teal,
          'Counter flow: intake, customer updates, deposits, balances, and collection.',
          '/dashboard'),
      _roleCard(
          AppRole.technician,
          LucideIcons.wrench,
          AppColors.primary,
          'Assigned jobs only. Repair progress, parts, notes, and no money panels.',
          '/jobs'),
    ];

    final hero =
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _pill('Portfolio demo for phone repair shops', LucideIcons.smartphone,
          _teal),
      const SizedBox(height: 22),
      Text('Run the repair counter', style: hs(AppColors.textPrimary)),
      SizedBox(
        height: headline * 1.18,
        child: Align(
          alignment: Alignment.centerLeft,
          child: AnimatedTextKit(
            repeatForever: true,
            pause: const Duration(milliseconds: 650),
            displayFullTextOnTap: false,
            stopPauseOnTap: false,
            animatedTexts: [
              RotateAnimatedText('without chaos.',
                  duration: const Duration(milliseconds: 2300),
                  textStyle: hs(AppColors.primary)),
              RotateAnimatedText('intake to collection.',
                  duration: const Duration(milliseconds: 2300),
                  textStyle: hs(_teal)),
              RotateAnimatedText('balances clear.',
                  duration: const Duration(milliseconds: 2300),
                  textStyle: hs(_purple)),
            ],
          ),
        ),
      ),
      const SizedBox(height: 18),
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: Text(
          'RepairOS turns a busy phone repair shop into one clear workflow: intake, diagnosis, approval, parts, repair, payment, and collection, with separate views for owner, front desk, and technicians.',
          style:
              _ts(16, FontWeight.w500, AppColors.textSecondary, height: 1.65),
        ),
      ),
      const SizedBox(height: 26),
      Wrap(spacing: 12, runSpacing: 12, children: [
        FilledButton.icon(
          onPressed: () => _enter('/dashboard'),
          icon: const Icon(LucideIcons.arrowRight, size: 18),
          label: const Text('Enter demo'),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            textStyle:
                const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
          ),
        ),
        OutlinedButton.icon(
          onPressed: () => _enter('/jobs'),
          icon: const Icon(LucideIcons.clipboardList, size: 18),
          label: const Text('View jobs'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            textStyle:
                const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
        ),
      ]),
      const SizedBox(height: 24),
      Wrap(spacing: 9, runSpacing: 9, children: [
        _pill('PIN privacy', LucideIcons.lock, _purple),
        _pill('Deposits and balances', LucideIcons.wallet, AppColors.success),
        _pill('Role-based views', LucideIcons.userCheck, _teal),
      ]),
      const SizedBox(height: 24),
      Row(children: [
        Expanded(
            child: _stat('Active jobs', active, LucideIcons.clipboardList,
                AppColors.primary)),
        const SizedBox(width: 10),
        Expanded(
            child: _stat(
                'Ready now', ready, LucideIcons.checkCheck, AppColors.success)),
        const SizedBox(width: 10),
        Expanded(
            child: _stat('Collected', collected, LucideIcons.wallet, _teal,
                prefix: '₦')),
      ]),
    ])
            .animate()
            .fadeIn(duration: 520.ms)
            .slideY(begin: 0.04, end: 0, duration: 520.ms);

    final preview = Stack(clipBehavior: Clip.none, children: [
      Container(
        padding: const EdgeInsets.all(14),
        decoration: _glass(radius: 30),
        child: Column(children: [
          Row(children: [
            Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                    color: AppColors.danger, shape: BoxShape.circle)),
            const SizedBox(width: 7),
            Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                    color: AppColors.warning, shape: BoxShape.circle)),
            const SizedBox(width: 7),
            Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                    color: AppColors.success, shape: BoxShape.circle)),
            const SizedBox(width: 14),
            Expanded(
                child: Text('RepairOS preview',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _ts(13, FontWeight.w900, AppColors.textSecondary))),
            _pill('Auto tour', LucideIcons.play, AppColors.primary),
          ]),
          const SizedBox(height: 14),
          CarouselSlider.builder(
            itemCount: 3,
            itemBuilder: (context, index, realIndex) {
              if (index == 0) return _dashboard(store, active, ready);
              if (index == 1) return _jobs(store);
              return _payments(store);
            },
            options: CarouselOptions(
              height: desktop ? 430 : 400,
              viewportFraction: 1,
              autoPlay: true,
              autoPlayInterval: const Duration(milliseconds: 3600),
              autoPlayAnimationDuration: const Duration(milliseconds: 750),
              autoPlayCurve: Curves.easeOutCubic,
              enlargeCenterPage: false,
              onPageChanged: (index, reason) => setState(() => _index = index),
            ),
          ),
          const SizedBox(height: 16),
          AnimatedSmoothIndicator(
            activeIndex: _index,
            count: 3,
            effect: const ExpandingDotsEffect(
              dotWidth: 8,
              dotHeight: 8,
              expansionFactor: 3.2,
              spacing: 7,
              activeDotColor: AppColors.primary,
              dotColor: AppColors.border,
            ),
          ),
        ]),
      ),
      Positioned(
        right: -4,
        top: 58,
        child: _pill('$ready ready', LucideIcons.checkCheck, AppColors.success)
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .moveY(
                begin: -4, end: 4, duration: 1800.ms, curve: Curves.easeInOut),
      ),
      Positioned(
        left: -4,
        bottom: 54,
        child: _pill('Balances tracked', LucideIcons.wallet, _teal)
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .moveY(
                begin: 4, end: -4, duration: 2000.ms, curve: Curves.easeInOut),
      ),
    ])
        .animate(delay: 140.ms)
        .fadeIn(duration: 560.ms)
        .slideY(begin: 0.05, end: 0, duration: 560.ms);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(children: [
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF081426), AppColors.bg, Color(0xFF102A52)],
              ),
            ),
          ),
        ),
        Positioned.fill(
            child: Opacity(
                opacity: 0.55,
                child: SvgPicture.string(_backgroundSvg, fit: BoxFit.cover))),
        Positioned(
          top: -150,
          right: -90,
          child: Container(
            width: 380,
            height: 380,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [
                AppColors.primary.withValues(alpha: 0.34),
                Colors.transparent
              ]),
            ),
          ),
        ),
        Positioned(
          top: 420,
          left: -160,
          child: Container(
            width: 360,
            height: 360,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                  colors: [_teal.withValues(alpha: 0.22), Colors.transparent]),
            ),
          ),
        ),
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confetti,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            emissionFrequency: 0.04,
            numberOfParticles: 18,
            maxBlastForce: 18,
            minBlastForce: 7,
            gravity: 0.22,
            colors: const [
              AppColors.primary,
              _teal,
              AppColors.success,
              _purple,
              Colors.white
            ],
          ),
        ),
        SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(pad, 22, pad, 42),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1240),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Shimmer.fromColors(
                          baseColor: AppColors.primary,
                          highlightColor: Colors.white,
                          period: const Duration(milliseconds: 2200),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(14)),
                            child: const Icon(LucideIcons.wrench,
                                color: Colors.white, size: 22),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('RepairOS',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: _ts(18, FontWeight.w900,
                                        AppColors.textPrimary,
                                        spacing: -0.4)),
                                Text('FixPoint Phone Repairs',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: _ts(12, FontWeight.w500,
                                        AppColors.textMuted)),
                              ]),
                        ),
                        if (tablet) ...[
                          _pill('No login needed', LucideIcons.checkCheck,
                              AppColors.success),
                          const SizedBox(width: 12),
                        ],
                        FilledButton(
                          onPressed: () => _enter('/dashboard'),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 18, vertical: 15),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                          ),
                          child: const Text('Enter demo'),
                        ),
                      ])
                          .animate()
                          .fadeIn(duration: 420.ms)
                          .slideY(begin: -0.04, end: 0, duration: 420.ms),
                      SizedBox(height: desktop ? 64 : 42),
                      if (desktop)
                        Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(flex: 11, child: hero),
                              const SizedBox(width: 44),
                              Expanded(flex: 10, child: preview),
                            ])
                      else
                        Column(children: [
                          hero,
                          const SizedBox(height: 34),
                          preview,
                        ]),
                      const SizedBox(height: 54),
                      _section(
                        'Workflow',
                        'One clear path from counter to collection',
                        'Every repair moves through visible states, so nobody has to guess where a phone is or who owes balance.',
                      )
                          .animate()
                          .fadeIn(duration: 480.ms)
                          .slideY(begin: 0.04, end: 0, duration: 480.ms),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 104,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: steps.length,
                          separatorBuilder: (_, __) => const Padding(
                            padding: EdgeInsets.only(top: 34),
                            child: Icon(LucideIcons.chevronRight,
                                size: 18, color: AppColors.textMuted),
                          ),
                          itemBuilder: (context, index) {
                            final step = steps[index];
                            return Container(
                              width: 168,
                              padding: const EdgeInsets.all(15),
                              decoration: _glass(radius: 19),
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(step.$1, size: 20, color: step.$4),
                                    const SizedBox(height: 11),
                                    Text(step.$2,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: _ts(14, FontWeight.w900,
                                            AppColors.textPrimary)),
                                    const SizedBox(height: 3),
                                    Text(step.$3,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: _ts(11.5, FontWeight.w500,
                                            AppColors.textMuted)),
                                  ]),
                            )
                                .animate(delay: (index * 70).ms)
                                .fadeIn(duration: 420.ms)
                                .slideY(begin: 0.08, end: 0, duration: 420.ms);
                          },
                        ),
                      ),
                      const SizedBox(height: 54),
                      _section(
                        'Why it feels professional',
                        'Built around the real stress points',
                        'Repair shops lose time on missing PINs, unclear balances, waiting parts, and technicians seeing money they should not see.',
                      ),
                      const SizedBox(height: 22),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: features.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: desktop ? 3 : (tablet ? 2 : 1),
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          mainAxisExtent: tablet ? 176 : 158,
                        ),
                        itemBuilder: (context, index) =>
                            _featureCard(features[index])
                                .animate(delay: (index * 60).ms)
                                .fadeIn(duration: 440.ms)
                                .slideY(begin: 0.05, end: 0, duration: 440.ms),
                      ),
                      const SizedBox(height: 54),
                      _section(
                        'Choose a view',
                        'Enter as the person doing the work',
                        'The same shop data changes shape by role. That is the fastest way to understand the product.',
                      ),
                      const SizedBox(height: 22),
                      if (desktop)
                        Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: roles[0]),
                              const SizedBox(width: 14),
                              Expanded(child: roles[1]),
                              const SizedBox(width: 14),
                              Expanded(child: roles[2]),
                            ])
                      else
                        Column(children: [
                          roles[0],
                          const SizedBox(height: 12),
                          roles[1],
                          const SizedBox(height: 12),
                          roles[2],
                        ]),
                      const SizedBox(height: 54),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(desktop ? 34 : 24),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [AppColors.primary, _teal],
                          ),
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                                color:
                                    AppColors.primary.withValues(alpha: 0.28),
                                blurRadius: 34,
                                offset: const Offset(0, 18))
                          ],
                        ),
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 22,
                          runSpacing: 20,
                          children: [
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 680),
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Ready to see the shop move?',
                                        style: _ts(
                                            30, FontWeight.w900, Colors.white,
                                            height: 1.12, spacing: -0.7)),
                                    const SizedBox(height: 9),
                                    Text(
                                      'Enter the demo, switch roles, create a job, collect a balance, then reset the data when you are done.',
                                      style: _ts(14.5, FontWeight.w500,
                                          const Color(0xFFE8F2FF),
                                          height: 1.55),
                                    ),
                                  ]),
                            ),
                            FilledButton.icon(
                              onPressed: () => _enter('/dashboard'),
                              icon:
                                  const Icon(LucideIcons.arrowRight, size: 18),
                              label: const Text('Enter RepairOS'),
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.primary,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 22, vertical: 18),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16)),
                                textStyle: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w900),
                              ),
                            ),
                          ],
                        ),
                      )
                          .animate()
                          .fadeIn(duration: 520.ms)
                          .slideY(begin: 0.04, end: 0, duration: 520.ms),
                      const SizedBox(height: 26),
                      Center(
                        child: Text(
                          'RepairOS portfolio demo • Fictional shop data • Reset anytime inside the app',
                          textAlign: TextAlign.center,
                          style: _ts(12, FontWeight.w500, AppColors.textMuted),
                        ),
                      ),
                    ]),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

class _Feature {
  final IconData icon;
  final String title;
  final String body;
  final Color color;
  const _Feature(this.icon, this.title, this.body, this.color);
}

const String _backgroundSvg = r"""
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1440 900" preserveAspectRatio="xMidYMid slice">
  <defs>
    <pattern id="grid" width="72" height="72" patternUnits="userSpaceOnUse">
      <path d="M72 0H0V72" fill="none" stroke="#2F7DFF" stroke-opacity="0.13" stroke-width="1"/>
    </pattern>
    <linearGradient id="wave" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="#2F7DFF" stop-opacity="0.34"/>
      <stop offset="0.55" stop-color="#2DD4BF" stop-opacity="0.18"/>
      <stop offset="1" stop-color="#A78BFA" stop-opacity="0.22"/>
    </linearGradient>
  </defs>
  <rect width="1440" height="900" fill="url(#grid)"/>
  <path d="M-80 650 C220 520 360 760 650 620 S1080 360 1540 520" fill="none" stroke="url(#wave)" stroke-width="3"/>
  <path d="M-80 720 C260 590 430 820 720 690 S1120 450 1540 600" fill="none" stroke="url(#wave)" stroke-width="2" opacity="0.65"/>
  <circle cx="1180" cy="150" r="190" fill="none" stroke="#2F7DFF" stroke-opacity="0.18" stroke-width="2"/>
  <circle cx="1180" cy="150" r="285" fill="none" stroke="#2DD4BF" stroke-opacity="0.10" stroke-width="2"/>
  <circle cx="180" cy="760" r="150" fill="none" stroke="#A78BFA" stroke-opacity="0.13" stroke-width="2"/>
</svg>
""";
