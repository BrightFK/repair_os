import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'state/store.dart';
import 'state/role.dart';
import 'widgets/role_switcher.dart';
import 'theme.dart';
import 'pages/dashboard_page.dart';
import 'pages/jobs_page.dart';
import 'pages/job_detail_page.dart';
import 'pages/payments_page.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppStore()..load(),
      child: const RepairOSApp(),
    ),
  );
}

class RepairOSApp extends StatelessWidget {
  const RepairOSApp({super.key});

  @override
  Widget build(BuildContext context) {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        ShellRoute(
          builder: (context, state, child) => AppShell(child: child),
          routes: [
            GoRoute(path: '/', builder: (_, __) => const DashboardPage()),
            GoRoute(path: '/jobs', builder: (_, __) => const JobsPage()),
            GoRoute(
              path: '/jobs/:id',
              builder: (_, state) => JobDetailPage(jobId: state.pathParameters['id']!),
            ),
            GoRoute(path: '/payments', builder: (_, __) => const PaymentsPage()),
          ],
        ),
      ],
    );

    return MaterialApp.router(
      title: 'RepairOS',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      routerConfig: router,
    );
  }
}

class AppShell extends StatelessWidget {
  final Widget child;
  const AppShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final location = GoRouterState.of(context).uri.path;
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= 900;
    final compactTopBar = width < 520;

    final navItems = [
      _NavItem('/', 'Dashboard', Icons.space_dashboard_outlined, Icons.space_dashboard),
      _NavItem('/jobs', 'Jobs', Icons.list_alt_outlined, Icons.list_alt),
      if (store.role != AppRole.technician)
        _NavItem('/payments', 'Payments', Icons.payments_outlined, Icons.payments),
    ];

    Widget buildTopBar({required bool compact}) {
      return Container(
        height: 64,
        padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 24),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(Icons.build_circle, color: Colors.white, size: 20),
            ),
            if (!compact) ...[
              const SizedBox(width: 10),
              const Text('RepairOS',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: -0.3)),
            ],
            const Spacer(),
            if (compact)
              IconButton(
                onPressed: () async {
                  await store.resetDemo();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Demo data reset')),
                    );
                  }
                },
                icon: const Icon(Icons.refresh, size: 18, color: AppColors.textSecondary),
                tooltip: 'Reset demo',
                style: IconButton.styleFrom(
                  padding: const EdgeInsets.all(8),
                  minimumSize: const Size(36, 36),
                ),
              )
            else
              TextButton.icon(
                onPressed: () async {
                  await store.resetDemo();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Demo data reset')),
                    );
                  }
                },
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('Reset demo'),
              ),
            SizedBox(width: compact ? 4 : 8),
            const RoleSwitcher(),
          ],
        ),
      );
    }

    if (!isWide) {
      return Scaffold(
        backgroundColor: AppColors.bg,
        body: Column(
          children: [
            buildTopBar(compact: compactTopBar),
            Expanded(child: child),
            Container(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: navItems.map((item) {
                  final selected = _isSelected(location, item.path);
                  return Expanded(
                    child: InkWell(
                      onTap: () => context.go(item.path),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(selected ? item.activeIcon : item.icon,
                                size: 22,
                                color: selected ? AppColors.primary : AppColors.textMuted),
                            const SizedBox(height: 4),
                            Text(item.label,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: selected ? AppColors.primary : AppColors.textMuted,
                                )),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Row(
        children: [
          Container(
            width: 240,
            color: AppColors.surface,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 64,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: AppColors.border)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: const Icon(Icons.build_circle, color: Colors.white, size: 18),
                      ),
                      const SizedBox(width: 10),
                      const Text('RepairOS',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: -0.3)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 8, 20, 8),
                  child: Text('MENU',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 1)),
                ),
                ...navItems.map((item) {
                  final selected = _isSelected(location, item.path);
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => context.go(item.path),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                        decoration: BoxDecoration(
                          color: selected ? AppColors.primarySoft : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(selected ? item.activeIcon : item.icon,
                                size: 18,
                                color: selected ? AppColors.primary : AppColors.textSecondary),
                            const SizedBox(width: 10),
                            Text(item.label,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                                  color: selected ? AppColors.primary : AppColors.textSecondary,
                                )),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
                const Spacer(),
                Container(
                  margin: const EdgeInsets.all(12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.bg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.info_outline, size: 14, color: AppColors.textSecondary),
                          SizedBox(width: 6),
                          Text('Portfolio demo',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Text('Data is seeded locally. No backend.',
                          style: TextStyle(fontSize: 11, color: AppColors.textSecondary, height: 1.4)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const VerticalDivider(width: 1, color: AppColors.border),
          Expanded(
            child: Column(
              children: [
                buildTopBar(compact: false),
                Expanded(child: child),
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool _isSelected(String location, String path) {
    if (path == '/') return location == '/';
    return location.startsWith(path);
  }
}

class _NavItem {
  final String path;
  final String label;
  final IconData icon;
  final IconData activeIcon;
  _NavItem(this.path, this.label, this.icon, this.activeIcon);
}
