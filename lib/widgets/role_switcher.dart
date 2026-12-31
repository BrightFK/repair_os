import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/store.dart';
import '../state/role.dart';
import '../theme.dart';

class RoleSwitcher extends StatelessWidget {
  const RoleSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final narrow = MediaQuery.of(context).size.width < 600;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: narrow ? 2 : 4, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!narrow) ...[
            const SizedBox(width: 8),
            const Icon(Icons.person_outline, size: 16, color: AppColors.textSecondary),
            const SizedBox(width: 6),
          ],
          DropdownButtonHideUnderline(
            child: DropdownButton<AppRole>(
              value: store.role,
              isDense: true,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              icon: const Icon(Icons.expand_more, size: 16, color: AppColors.textSecondary),
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              items: AppRole.values
                  .map((r) => DropdownMenuItem(value: r, child: Text(r.label)))
                  .toList(),
              onChanged: (v) {
                if (v != null) store.setRole(v);
              },
            ),
          ),
          if (store.role == AppRole.technician) ...[
            Container(width: 1, height: 18, color: AppColors.border, margin: const EdgeInsets.symmetric(horizontal: 6)),
            DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: store.currentTech,
                isDense: true,
                icon: const Icon(Icons.expand_more, size: 16, color: AppColors.textSecondary),
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                items: store.staff
                    .where((s) => s.role == 'technician')
                    .map((s) => DropdownMenuItem(value: s.id, child: Text(s.name.split(' ').first)))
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
