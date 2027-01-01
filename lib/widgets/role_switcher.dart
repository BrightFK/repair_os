import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/store.dart';
import '../state/role.dart';
import '../theme.dart';

class RoleSwitcher extends StatelessWidget {
  const RoleSwitcher({super.key});

  String _short(AppRole r) => switch (r) {
        AppRole.owner => 'Owner',
        AppRole.frontDesk => 'Front Desk',
        AppRole.technician => 'Technician',
      };

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final phone = MediaQuery.sizeOf(context).width < 600;
    final techs = store.staff.where((s) => s.role == 'technician').toList();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: AppColors.primarySoft,
            child: Icon(
              store.role == AppRole.owner
                  ? Icons.workspace_premium_outlined
                  : store.role == AppRole.frontDesk
                      ? Icons.support_agent_outlined
                      : Icons.build_outlined,
              size: 15,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 4),
          DropdownButtonHideUnderline(
            child: DropdownButton<AppRole>(
              value: store.role,
              isDense: true,
              icon: const Icon(Icons.expand_more,
                  size: 16, color: AppColors.textSecondary),
              style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700),
              selectedItemBuilder: (_) => AppRole.values
                  .map((r) => Align(
                        alignment: Alignment.centerLeft,
                        child: Text(phone && r == AppRole.frontDesk
                            ? 'Front'
                            : _short(r)),
                      ))
                  .toList(),
              items: AppRole.values
                  .map((r) => DropdownMenuItem(value: r, child: Text(r.label)))
                  .toList(),
              onChanged: (v) {
                if (v != null) store.setRole(v);
              },
            ),
          ),
          if (store.role == AppRole.technician) ...[
            Container(
                width: 1,
                height: 20,
                color: AppColors.border,
                margin: const EdgeInsets.symmetric(horizontal: 6)),
            DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: store.currentTech,
                isDense: true,
                icon: const Icon(Icons.expand_more,
                    size: 16, color: AppColors.textSecondary),
                style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700),
                items: techs
                    .map((s) => DropdownMenuItem(
                        value: s.id, child: Text(s.name.split(' ').first)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) store.setTech(v);
                },
              ),
            ),
          ],
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}
