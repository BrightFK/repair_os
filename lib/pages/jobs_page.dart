import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../data/models.dart';
import '../state/role.dart';
import '../state/store.dart';
import '../theme.dart';
import '../widgets/job_form_dialog.dart';
import '../widgets/status_chip.dart';

class JobsPage extends StatefulWidget {
  const JobsPage({super.key});

  @override
  State<JobsPage> createState() => _JobsPageState();
}

class _JobsPageState extends State<JobsPage> {
  final _searchController = TextEditingController();
  String _query = '';
  JobStatus? _filter;
  String _sort = 'newest';
  final _sortNotifier = ValueNotifier<String?>('newest');
  final _sortNotifier = ValueNotifier<String?>('newest');

  @override
  void dispose() {
    _searchController.dispose();
    _sortNotifier.dispose();
    _sortNotifier.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = context.read<AppStore>();
    if (!store.canSeeMoney && _sort == 'balance') {
      _sort = 'newest';
      _sortNotifier.value = 'newest';
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = context.read<AppStore>();
    if (!store.canSeeMoney && _sort == 'balance') {
      _sort = 'newest';
      _sortNotifier.value = 'newest';
    }
  }

  String _money(int n) {
    final s = n.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return '\u20A6${buf.toString()}';
  }

  String _ageLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    final days = today.difference(day).inDays;
    if (days <= 0) return 'Today';
    if (days == 1) return 'Yesterday';
    if (days < 7) return '${days}d ago';
    if (days < 30) return '${(days / 7).floor()}w ago';
    return '${(days / 30).floor()}mo ago';
  }

  IconData _deviceIcon(String device) {
    final d = device.toLowerCase();
    if (d.contains('ipad') || d.contains('tablet')) {
      return LucideIcons.tablet;
    }
    if (d.contains('macbook') || d.contains('laptop')) {
      return LucideIcons.laptop;
    }
    return LucideIcons.smartphone;
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  (String, String, Color) _moneyInfo(Job j) {
    if (j.status == JobStatus.received || j.status == JobStatus.diagnosing) {
      return (_money(j.estimatedPrice), 'estimate', AppColors.textSecondary);
    }
    if (j.status == JobStatus.collected) {
      return (_money(j.finalPrice), 'paid in full', AppColors.success);
    }
    if (j.balance > 0) {
      return (_money(j.balance), 'balance left', AppColors.warning);
    }
    return (_money(j.finalPrice), 'paid', AppColors.success);
  }

  Widget _filterChip(
      String label, int count, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : AppColors.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                  color: selected ? AppColors.primary : AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 7),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: selected ? const Color(0x33FFFFFF) : AppColors.bg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: selected ? Colors.white : AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _headerLabel(String text, {bool right = false}) {
    return Text(
      text,
      textAlign: right ? TextAlign.right : TextAlign.left,
      style: const TextStyle(
        fontSize: 10.5,
        fontWeight: FontWeight.w800,
        color: AppColors.textMuted,
        letterSpacing: 0.7,
      ),
    );
  }

  Widget _deviceBox(Job j) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(_deviceIcon(j.device), size: 19, color: AppColors.primary),
    );
  }

  Widget _wideRow(AppStore store, Job j, int index, bool showTech) {
    final customer = store.customerOf(j.customerId);
    final techName = store.techOf(j.assignedTo)?.name ?? 'Unassigned';
    final (amount, moneyLabel, moneyColor) = _moneyInfo(j);
    return InkWell(
      key: ValueKey(j.id),
      onTap: () => context.go('/jobs/${j.id}'),
      hoverColor: AppColors.primarySoft,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            _deviceBox(j),
            const SizedBox(width: 12),
            SizedBox(
              width: 170,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(j.device,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 13.5, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 3),
                  Text('${j.id} \u2022 ${_ageLabel(j.createdAt)}',
                      style: const TextStyle(
                          fontSize: 11.5, color: AppColors.textMuted)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      '${customer?.name ?? 'Unknown'} \u2022 ${customer?.phone ?? ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 3),
                  Text(j.fault,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 12.5, color: AppColors.textSecondary)),
                ],
              ),
            ),
            if (showTech) ...[
              const SizedBox(width: 12),
              SizedBox(
                width: 130,
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: AppColors.primarySoft,
                      child: Text(_initials(techName),
                          style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(techName.split(' ').first,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 12.5, color: AppColors.textSecondary)),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(width: 12),
            SizedBox(
              width: 150,
              child: Align(
                  alignment: Alignment.centerLeft,
                  child: StatusChip(status: j.status)),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 130,
              child: store.canSeeMoney
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(amount,
                            style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: moneyColor)),
                        const SizedBox(height: 3),
                        Text(moneyLabel,
                            style: const TextStyle(
                                fontSize: 11, color: AppColors.textMuted)),
                      ],
                    )
                  : Text(_ageLabel(j.createdAt),
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                          fontSize: 12.5, color: AppColors.textSecondary)),
            ),
            const SizedBox(width: 8),
            const Icon(LucideIcons.chevronRight,
                size: 18, color: AppColors.textMuted),
          ],
        ),
      ),
    )
        .animate(delay: (index.clamp(0, 8) * 45).ms)
        .fadeIn(duration: 260.ms)
        .slideY(begin: 0.08, end: 0, duration: 260.ms, curve: Curves.easeOut);
  }

  Widget _narrowRow(AppStore store, Job j, int index) {
    final customer = store.customerOf(j.customerId);
    final techName = store.techOf(j.assignedTo)?.name ?? 'Unassigned';
    final (amount, _, moneyColor) = _moneyInfo(j);
    return InkWell(
      key: ValueKey(j.id),
      onTap: () => context.go('/jobs/${j.id}'),
      hoverColor: AppColors.primarySoft,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _deviceBox(j),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(j.device,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 13.5, fontWeight: FontWeight.w700)),
                      ),
                      if (store.canSeeMoney)
                        Text(amount,
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: moneyColor)),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text('${customer?.name ?? 'Unknown'} \u2022 ${j.fault}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 12.5, color: AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      StatusChip(status: j.status),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                            '${techName.split(' ').first} \u2022 ${_ageLabel(j.createdAt)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 11.5, color: AppColors.textMuted)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Icon(LucideIcons.chevronRight,
                size: 18, color: AppColors.textMuted),
          ],
        ),
      ),
    )
        .animate(delay: (index.clamp(0, 8) * 45).ms)
        .fadeIn(duration: 260.ms)
        .slideY(begin: 0.08, end: 0, duration: 260.ms, curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final all = [...store.visibleJobs];
    final active = all.where((j) => j.status != JobStatus.collected).length;
    final ready = all.where((j) => j.status == JobStatus.ready).length;
    final effectiveSort =
        (_sort == 'balance' && !store.canSeeMoney) ? 'newest' : _sort;

    var jobs = all.where((j) {
      if (_filter != null && j.status != _filter) return false;
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      final customer = store.customerOf(j.customerId);
      final techName = store.techOf(j.assignedTo)?.name ?? '';
      return j.id.toLowerCase().contains(q) ||
          j.device.toLowerCase().contains(q) ||
          j.imei.toLowerCase().contains(q) ||
          j.fault.toLowerCase().contains(q) ||
          j.status.label.toLowerCase().contains(q) ||
          techName.toLowerCase().contains(q) ||
          (customer?.name.toLowerCase().contains(q) ?? false) ||
          (customer?.phone.contains(q) ?? false);
    }).toList();

    jobs.sort((a, b) {
      switch (effectiveSort) {
        case 'oldest':
          return a.createdAt.compareTo(b.createdAt);
        case 'device':
          return a.device.toLowerCase().compareTo(b.device.toLowerCase());
        case 'balance':
          return b.balance.compareTo(a.balance);
        default:
          return b.createdAt.compareTo(a.createdAt);
      }
    });

    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 720;
        final showTech = constraints.maxWidth >= 960;
        final pad = narrow ? 16.0 : 28.0;

        final searchField = TextField(
          controller: _searchController,
          onChanged: (v) => setState(() => _query = v),
          decoration: InputDecoration(
            prefixIcon: const Icon(LucideIcons.search,
                size: 18, color: AppColors.textMuted),
            hintText: 'Search job, customer, phone, device, fault, IMEI',
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                    icon: const Icon(LucideIcons.x,
                        size: 17, color: AppColors.textMuted),
                  ),
          ),
        );

        final sortDropdown = DropdownButton2<String>(
          valueListenable: _sortNotifier,
          isExpanded: true,
          underline: const SizedBox.shrink(),
          style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary),
          items: [
            const DropdownItem(value: 'newest', child: Text('Newest first')),
            const DropdownItem(value: 'oldest', child: Text('Oldest first')),
            const DropdownItem(value: 'device', child: Text('Device A-Z')),
            if (store.canSeeMoney)
              const DropdownItem(
                  value: 'balance', child: Text('Highest balance')),
          ],
          onChanged: (v) {
            if (v == null) return;
            _sortNotifier.value = v;
            setState(() => _sort = v);
          },
          buttonStyleData: ButtonStyleData(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.bg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
          ),
          iconStyleData: const IconStyleData(
            icon: Icon(LucideIcons.chevronDown,
                size: 16, color: AppColors.textSecondary),
          ),
          dropdownStyleData: DropdownStyleData(
            maxHeight: 260,
            offset: const Offset(0, -6),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
          ),
          menuItemStyleData: const MenuItemStyleData(
            padding: EdgeInsets.symmetric(horizontal: 12),
          ),
        );

        return Padding(
          padding: EdgeInsets.fromLTRB(pad, 20, pad, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Repair jobs',
                            style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5)),
                        const SizedBox(height: 4),
                        Text(
                            '${all.length} jobs \u2022 $active active \u2022 $ready ready for collection',
                            style: const TextStyle(
                                fontSize: 13, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  if (store.role != AppRole.technician)
                    FilledButton.icon(
                      onPressed: () => showDialog(
                        context: context,
                        builder: (_) => const JobFormDialog(),
                      ),
                      icon: const Icon(LucideIcons.plus, size: 17),
                      label: const Text('New Job'),
                    ),
                ],
              )
                  .animate()
                  .fadeIn(duration: 300.ms)
                  .slideY(begin: 0.06, end: 0, duration: 300.ms),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: narrow
                    ? Column(children: [
                        searchField,
                        const SizedBox(height: 10),
                        sortDropdown
                      ])
                    : Row(children: [
                        Expanded(child: searchField),
                        const SizedBox(width: 12),
                        SizedBox(width: 200, child: sortDropdown)
                      ]),
              )
                  .animate(delay: 60.ms)
                  .fadeIn(duration: 300.ms)
                  .slideY(begin: 0.06, end: 0, duration: 300.ms),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _filterChip('All jobs', all.length, _filter == null,
                        () => setState(() => _filter = null)),
                    for (final status in JobStatus.values)
                      _filterChip(
                        status.label,
                        all.where((j) => j.status == status).length,
                        _filter == status,
                        () => setState(() => _filter = status),
                      ),
                  ],
                ),
              ).animate(delay: 100.ms).fadeIn(duration: 300.ms),
              const SizedBox(height: 12),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: jobs.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(LucideIcons.search,
                                  size: 36, color: AppColors.textMuted),
                              const SizedBox(height: 10),
                              const Text('No jobs match your search',
                                  style:
                                      TextStyle(fontWeight: FontWeight.w700)),
                              const SizedBox(height: 4),
                              const Text(
                                  'Try another name, phone, device, or status.',
                                  style: TextStyle(
                                      fontSize: 12.5,
                                      color: AppColors.textSecondary)),
                              const SizedBox(height: 12),
                              TextButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {
                                    _query = '';
                                    _filter = null;
                                  });
                                },
                                child: const Text('Clear search and filters'),
                              ),
                            ],
                          ),
                        )
                      : Column(
                          children: [
                            if (!narrow)
                              Container(
                                color: AppColors.bg,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 10),
                                child: Row(
                                  children: [
                                    const SizedBox(width: 40),
                                    const SizedBox(width: 12),
                                    SizedBox(
                                        width: 170,
                                        child: _headerLabel('DEVICE')),
                                    const SizedBox(width: 12),
                                    Expanded(
                                        child:
                                            _headerLabel('CUSTOMER AND FAULT')),
                                    if (showTech) ...[
                                      const SizedBox(width: 12),
                                      SizedBox(
                                          width: 130,
                                          child: _headerLabel('TECHNICIAN')),
                                    ],
                                    const SizedBox(width: 12),
                                    SizedBox(
                                        width: 150,
                                        child: _headerLabel('STATUS')),
                                    const SizedBox(width: 12),
                                    SizedBox(
                                      width: 130,
                                      child: _headerLabel(
                                          store.canSeeMoney
                                              ? 'MONEY'
                                              : 'RECEIVED',
                                          right: true),
                                    ),
                                    const SizedBox(width: 8),
                                    const SizedBox(width: 24),
                                  ],
                                ),
                              ),
                            Expanded(
                              child: ListView.separated(
                                itemCount: jobs.length,
                                separatorBuilder: (_, __) => const Divider(
                                    height: 1, indent: 16, endIndent: 16),
                                itemBuilder: (context, i) {
                                  final j = jobs[i];
                                  return narrow
                                      ? _narrowRow(store, j, i)
                                      : _wideRow(store, j, i, showTech);
                                },
                              ),
                            ),
                          ],
                        ),
                )
                    .animate(delay: 140.ms)
                    .fadeIn(duration: 320.ms)
                    .slideY(begin: 0.05, end: 0, duration: 320.ms),
              ),
            ],
          ),
        );
      },
    );
  }
}
