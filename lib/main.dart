import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';
import 'data/models.dart';
import 'pages/dashboard_page.dart';
import 'pages/landing_page.dart';
import 'pages/job_detail_page.dart';
import 'pages/jobs_page.dart';
import 'pages/payments_page.dart';
import 'state/role.dart';
import 'state/store.dart';
import 'theme.dart';
import 'widgets/role_switcher.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppStore()..load(),
      child: const RepairOSApp(),
    ),
  );
}

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (_, __) => const LandingPage()),
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(path: '/dashboard', builder: (_, __) => const DashboardPage()),
        GoRoute(path: '/jobs', builder: (_, __) => const JobsPage()),
        GoRoute(
          path: '/jobs/:id',
          builder: (_, state) =>
              JobDetailPage(jobId: state.pathParameters['id']!),
        ),
        GoRoute(path: '/payments', builder: (_, __) => const PaymentsPage()),
      ],
    ),
  ],
);

class RepairOSApp extends StatelessWidget {
  const RepairOSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ToastificationWrapper(
      child: MaterialApp.router(
        title: 'RepairOS',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        routerConfig: _router,
      ),
    );
  }
}

class _NavItem {
  final String path;
  final String label;
  final IconData icon;
  final int? badge;
  const _NavItem(this.path, this.label, this.icon, [this.badge]);
}

class AppShell extends StatelessWidget {
  final Widget child;
  const AppShell({super.key, required this.child});

  bool _selected(String location, String path) => path == '/dashboard'
      ? location == '/dashboard'
      : location.startsWith(path);

  String _title(String location) {
    if (location == '/dashboard') return 'Dashboard';
    if (location.startsWith('/jobs/')) return 'Job details';
    if (location.startsWith('/jobs')) return 'Jobs';
    if (location.startsWith('/payments')) return 'Payments';
    return 'RepairOS';
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final location = GoRouterState.of(context).uri.path;
    final width = MediaQuery.sizeOf(context).width;
    final desktop = width >= AppBreakpoints.desktop;
    final phone = width < AppBreakpoints.phone;
    final activeJobs =
        store.visibleJobs.where((j) => j.status != JobStatus.collected).length;

    final nav = <_NavItem>[
      const _NavItem('/dashboard', 'Dashboard', LucideIcons.layoutDashboard),
      _NavItem('/jobs', 'Jobs', LucideIcons.clipboardList, activeJobs),
      if (store.role != AppRole.technician)
        _NavItem(
            '/payments', 'Payments', LucideIcons.wallet, store.payments.length),
    ];

    if (!store.loaded) {
      return Scaffold(
        backgroundColor: AppColors.bg,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(LucideIcons.wrench,
                    color: Colors.white, size: 26),
              )
                  .animate()
                  .fadeIn(duration: 350.ms)
                  .slideY(begin: 0.12, end: 0, duration: 350.ms),
              const SizedBox(height: 18),
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              const Text('Loading RepairOS...',
                  style: TextStyle(color: AppColors.textSecondary)),
            ],
          ),
        ),
      );
    }

    final content = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1240),
        child: KeyedSubtree(
          key: ValueKey(location),
          child: child
              .animate()
              .fadeIn(duration: 280.ms)
              .slideY(begin: 0.015, end: 0, duration: 280.ms),
        ),
      ),
    );

    Future<void> reset() async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Reset demo data?'),
          content: const Text(
              'Jobs, payments, and new customers will return to the starting demo data.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Reset demo'),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;
      await store.resetDemo();
      if (!context.mounted) return;
      toastification.show(
        context: context,
        type: ToastificationType.success,
        style: ToastificationStyle.flat,
        title: const Text('Demo data reset'),
        autoCloseDuration: const Duration(seconds: 3),
      );
    }

    final topBar = Container(
      height: 64,
      padding: EdgeInsets.symmetric(horizontal: phone ? 14 : 24),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          if (!desktop) ...[
            InkWell(
              onTap: () => context.go('/'),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(10)),
                child: const Icon(LucideIcons.wrench,
                    color: Colors.white, size: 18),
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: desktop ? null : () => context.go('/'),
                  child: Text(
                    desktop ? _title(location) : 'RepairOS',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                        color: AppColors.textPrimary),
                  ),
                ),
                if (!phone)
                  Text(
                    'FixPoint Phone Repairs  \u2022  ${store.role.label}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 11.5, color: AppColors.textMuted),
                  ),
              ],
            ),
          ),
          if (phone)
            IconButton(
              onPressed: reset,
              icon: const Icon(LucideIcons.rotateCcw,
                  size: 19, color: AppColors.textSecondary),
              tooltip: 'Reset demo',
            )
          else
            OutlinedButton.icon(
              onPressed: reset,
              icon: const Icon(LucideIcons.rotateCcw, size: 16),
              label: const Text('Reset demo'),
            ),
          SizedBox(width: phone ? 2 : 10),
          const RoleSwitcher(),
        ],
      ),
    );

    if (!desktop) {
      final tabs = Container(
        padding: EdgeInsets.fromLTRB(phone ? 14 : 24, 10, phone ? 14 : 24, 12),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: Align(
          alignment: Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: nav.map((item) {
                  final sel = _selected(location, item.path);
                  return Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => context.go(item.path),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOut,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 9),
                        decoration: BoxDecoration(
                          color: sel ? AppColors.primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(item.icon,
                                size: 16,
                                color:
                                    sel ? Colors.white : AppColors.textMuted),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(item.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: sel
                                          ? Colors.white
                                          : AppColors.textSecondary)),
                            ),
                            if (item.badge != null) ...[
                              const SizedBox(width: 5),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: sel
                                      ? Colors.white.withValues(alpha: 0.22)
                                      : AppColors.primarySoft,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text('${item.badge}',
                                    style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: sel
                                            ? Colors.white
                                            : AppColors.primary)),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      );

      return Scaffold(
        backgroundColor: AppColors.bg,
        body: SafeArea(
          child: Column(
            children: [
              topBar,
              tabs,
              Expanded(child: content),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Row(
        children: [
          Container(
            width: 248,
            color: AppColors.navy,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 22),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: InkWell(
                    onTap: () => context.go('/'),
                    borderRadius: BorderRadius.circular(12),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(11)),
                          child: const Icon(LucideIcons.wrench,
                              color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 11),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('RepairOS',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.3)),
                              Text('FixPoint Phone Repairs',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      color: Color(0xFF9DB2D1), fontSize: 11)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text('MENU',
                      style: TextStyle(
                          color: Color(0xFF7E93B5),
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2)),
                ),
                const SizedBox(height: 10),
                ...nav.map((item) {
                  final sel = _selected(location, item.path);
                  return Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => context.go(item.path),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOut,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 13, vertical: 12),
                        decoration: BoxDecoration(
                          color: sel ? AppColors.primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(item.icon,
                                size: 19,
                                color: sel
                                    ? Colors.white
                                    : const Color(0xFFB9C9E2)),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Text(item.label,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: sel
                                        ? Colors.white
                                        : const Color(0xFFD6E1F2),
                                  )),
                            ),
                            if (item.badge != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: sel
                                      ? Colors.white.withValues(alpha: 0.2)
                                      : AppColors.navySoft,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text('${item.badge}',
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800)),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                const Spacer(),
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.navySoft,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF243A5F)),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(LucideIcons.info,
                              size: 15, color: Color(0xFF9DB2D1)),
                          SizedBox(width: 7),
                          Text('Portfolio demo',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700)),
                        ],
                      ),
                      SizedBox(height: 7),
                      Text(
                          'Seeded local data. Switch roles above to see permissions change.',
                          style: TextStyle(
                              color: Color(0xFF9DB2D1),
                              fontSize: 11.5,
                              height: 1.45)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              children: [
                topBar,
                Expanded(child: content),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
