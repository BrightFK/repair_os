import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../state/store.dart';
import '../state/role.dart';
import '../widgets/status_chip.dart';
import '../widgets/job_form_dialog.dart';
import '../data/models.dart';
import '../theme.dart';

class JobsPage extends StatefulWidget {
  const JobsPage({super.key});

  @override
  State<JobsPage> createState() => _JobsPageState();
}

class _JobsPageState extends State<JobsPage> {
  String _query = '';
  JobStatus? _filter;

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
    var jobs = [...store.visibleJobs]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      jobs = jobs.where((j) {
        final c = store.customerOf(j.customerId);
        return j.id.toLowerCase().contains(q) ||
            j.device.toLowerCase().contains(q) ||
            j.imei.toLowerCase().contains(q) ||
            (c?.name.toLowerCase().contains(q) ?? false) ||
            (c?.phone.contains(q) ?? false);
      }).toList();
    }
    if (_filter != null) {
      jobs = jobs.where((j) => j.status == _filter).toList();
    }

    return LayoutBuilder(builder: (context, constraints) {
      final narrow = constraints.maxWidth < 720;
      return Padding(
        padding: EdgeInsets.all(narrow ? 16 : 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (narrow) ...[
              Row(
                children: [
                  const Expanded(
                    child: Text('Repair jobs',
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4)),
                  ),
                  if (store.role != AppRole.technician)
                    IconButton.filled(
                      onPressed: () => showDialog(
                          context: context,
                          builder: (_) => const JobFormDialog()),
                      icon: const Icon(Icons.add, size: 18),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.all(10),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              const Text('Search, filter, and open any job',
                  style:
                      TextStyle(color: AppColors.textSecondary, fontSize: 13)),
            ] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Repair jobs',
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.4)),
                      SizedBox(height: 4),
                      Text('Search, filter, and open any job',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 13)),
                    ],
                  ),
                  const Spacer(),
                  if (store.role != AppRole.technician)
                    FilledButton.icon(
                      onPressed: () => showDialog(
                          context: context,
                          builder: (_) => const JobFormDialog()),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('New Job'),
                    ),
                ],
              ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: narrow
                  ? Column(
                      children: [
                        TextField(
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.search,
                                size: 18, color: AppColors.textMuted),
                            hintText: 'Search job, customer, phone, IMEI',
                          ),
                          onChanged: (v) => setState(() => _query = v),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: AppColors.bg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<JobStatus?>(
                              value: _filter,
                              isExpanded: true,
                              hint: const Text('All statuses',
                                  style: TextStyle(fontSize: 13)),
                              style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w500),
                              items: [
                                const DropdownMenuItem(
                                    value: null, child: Text('All statuses')),
                                ...JobStatus.values.map((s) => DropdownMenuItem(
                                    value: s, child: Text(s.label))),
                              ],
                              onChanged: (v) => setState(() => _filter = v),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: TextField(
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.search,
                                  size: 18, color: AppColors.textMuted),
                              hintText:
                                  'Search job no, customer, phone, or IMEI',
                            ),
                            onChanged: (v) => setState(() => _query = v),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: AppColors.bg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<JobStatus?>(
                              value: _filter,
                              hint: const Text('All statuses',
                                  style: TextStyle(fontSize: 13)),
                              style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w500),
                              items: [
                                const DropdownMenuItem(
                                    value: null, child: Text('All statuses')),
                                ...JobStatus.values.map((s) => DropdownMenuItem(
                                    value: s, child: Text(s.label))),
                              ],
                              onChanged: (v) => setState(() => _filter = v),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: jobs.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.search_off,
                              size: 40, color: AppColors.textMuted),
                          const SizedBox(height: 8),
                          Text('No jobs match your filter',
                              style: TextStyle(color: AppColors.textSecondary)),
                        ],
                      ),
                    )
                  : Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child:
                          narrow ? _cardList(store, jobs) : _table(store, jobs),
                    ),
            ),
          ],
        ),
      );
    });
  }

  Widget _table(AppStore store, List<Job> jobs) {
    return Column(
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
                  child: Text('JOB',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textMuted,
                          letterSpacing: 0.6))),
              SizedBox(
                  width: 140,
                  child: Text('DEVICE',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textMuted,
                          letterSpacing: 0.6))),
              Expanded(
                  child: Text('CUSTOMER',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textMuted,
                          letterSpacing: 0.6))),
              SizedBox(
                  width: 150,
                  child: Text('STATUS',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textMuted,
                          letterSpacing: 0.6))),
              SizedBox(
                  width: 90,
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
            itemCount: jobs.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final j = jobs[i];
              final c = store.customerOf(j.customerId);
              return InkWell(
                onTap: () => context.go('/jobs/${j.id}'),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 90,
                        child: Text(j.id,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 13)),
                      ),
                      SizedBox(
                        width: 140,
                        child: Text(j.device,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13)),
                      ),
                      Expanded(
                        child: Text(
                            '${c?.name ?? 'Unknown'}  \u2022  ${c?.phone ?? ''}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 13, color: AppColors.textSecondary)),
                      ),
                      SizedBox(width: 150, child: StatusChip(status: j.status)),
                      SizedBox(
                        width: 90,
                        child: Text(
                            store.canSeeMoney ? _money(j.finalPrice) : '\u2014',
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _cardList(AppStore store, List<Job> jobs) {
    return ListView.separated(
      itemCount: jobs.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final j = jobs[i];
        final c = store.customerOf(j.customerId);
        return InkWell(
          onTap: () => context.go('/jobs/${j.id}'),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text('${j.id}  \u2022  ${j.device}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 13)),
                    ),
                    if (store.canSeeMoney)
                      Text(_money(j.finalPrice),
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 13)),
                  ],
                ),
                const SizedBox(height: 4),
                Text('${c?.name ?? 'Unknown'}  \u2022  ${c?.phone ?? ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                StatusChip(status: j.status),
              ],
            ),
          ),
        );
      },
    );
  }
}
