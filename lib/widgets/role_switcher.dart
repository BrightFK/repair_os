import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../state/role.dart';
import '../state/store.dart';
import '../theme.dart';

class RoleSwitcher extends StatelessWidget {
  const RoleSwitcher({super.key});

  String _short(AppRole r) => switch (r) {
        AppRole.owner => 'Owner',
        AppRole.frontDesk => 'Front Desk',
        AppRole.technician => 'Technician',
      };

  String _detail(AppRole r) => switch (r) {
        AppRole.owner => 'Full access',
        AppRole.frontDesk => 'Intake and payments',
        AppRole.technician => 'Assigned jobs only',
      };

  IconData _icon(AppRole r) => switch (r) {
        AppRole.owner => LucideIcons.crown,
        AppRole.frontDesk => LucideIcons.headset,
        AppRole.technician => LucideIcons.wrench,
      };

  Color _soft(AppRole r) => switch (r) {
        AppRole.owner => AppColors.purpleSoft,
        AppRole.frontDesk => AppColors.tealSoft,
        AppRole.technician => AppColors.primarySoft,
      };

  Color _color(AppRole r) => switch (r) {
        AppRole.owner => AppColors.purple,
        AppRole.frontDesk => AppColors.teal,
        AppRole.technician => AppColors.primary,
      };

  DropdownStyleData _dropdownStyle(double width) => DropdownStyleData(
        width: width,
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final phone = MediaQuery.sizeOf(context).width < 600;
    final techs = store.staff.where((s) => s.role == 'technician').toList();
    final roleValue = ValueNotifier<AppRole?>(store.role);
    final techValue = ValueNotifier<String?>(store.currentTech);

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
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: _soft(store.role),
              shape: BoxShape.circle,
            ),
            child: Icon(_icon(store.role), size: 15, color: _color(store.role)),
          ),
          const SizedBox(width: 4),
          DropdownButton2<AppRole>(
            valueListenable: roleValue,
            isDense: true,
            underline: const SizedBox.shrink(),
            style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w700),
            iconStyleData: const IconStyleData(
              icon: Icon(LucideIcons.chevronDown,
                  size: 16, color: AppColors.textSecondary),
              iconSize: 16,
            ),
            buttonStyleData: const ButtonStyleData(
              height: 36,
              padding: EdgeInsets.symmetric(horizontal: 4),
            ),
            dropdownStyleData: _dropdownStyle(220),
            menuItemStyleData: const MenuItemStyleData(
              padding: EdgeInsets.symmetric(horizontal: 10),
            ),
            selectedItemBuilder: (_) => AppRole.values
                .map((r) => Align(
                      alignment: Alignment.centerLeft,
                      child: Text(phone && r == AppRole.frontDesk
                          ? 'Front'
                          : _short(r)),
                    ))
                .toList(),
            items: AppRole.values
                .map((r) => DropdownItem<AppRole>(
                      value: r,
                      height: 52,
                      child: Row(
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: _soft(r),
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: Icon(_icon(r), size: 16, color: _color(r)),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(r.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary)),
                                Text(_detail(r),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textMuted)),
                              ],
                            ),
                          ),
                          if (r == store.role)
                            const Icon(LucideIcons.check,
                                size: 16, color: AppColors.primary),
                        ],
                      ),
                    ))
                .toList(),
            onChanged: (v) {
              roleValue.value = v;
              if (v != null) store.setRole(v);
            },
          ),
          if (store.role == AppRole.technician) ...[
            Container(
                width: 1,
                height: 20,
                color: AppColors.border,
                margin: const EdgeInsets.symmetric(horizontal: 6)),
            DropdownButton2<String>(
              valueListenable: techValue,
              isDense: true,
              underline: const SizedBox.shrink(),
              style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700),
              iconStyleData: const IconStyleData(
                icon: Icon(LucideIcons.chevronDown,
                    size: 16, color: AppColors.textSecondary),
                iconSize: 16,
              ),
              buttonStyleData: const ButtonStyleData(
                height: 36,
                padding: EdgeInsets.symmetric(horizontal: 4),
              ),
              dropdownStyleData: _dropdownStyle(200),
              menuItemStyleData: const MenuItemStyleData(
                padding: EdgeInsets.symmetric(horizontal: 10),
              ),
              selectedItemBuilder: (_) => techs
                  .map((s) => Align(
                        alignment: Alignment.centerLeft,
                        child: Text(s.name.split(' ').first),
                      ))
                  .toList(),
              items: techs
                  .map((s) => DropdownItem<String>(
                        value: s.id,
                        height: 52,
                        child: Row(
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: AppColors.primarySoft,
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: const Icon(LucideIcons.user,
                                  size: 16, color: AppColors.primary),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(s.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textPrimary)),
                                  const Text('Technician',
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: AppColors.textMuted)),
                                ],
                              ),
                            ),
                            if (s.id == store.currentTech)
                              const Icon(LucideIcons.check,
                                  size: 16, color: AppColors.primary),
                          ],
                        ),
                      ))
                  .toList(),
              onChanged: (v) {
                techValue.value = v;
                if (v != null) store.setTech(v);
              },
            ),
          ],
          const SizedBox(width: 4),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms);
  }
}
