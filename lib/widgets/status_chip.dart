import 'package:flutter/material.dart';
import '../data/models.dart';
import '../theme.dart';

class StatusChip extends StatelessWidget {
  final JobStatus status;
  final bool compact;
  const StatusChip({super.key, required this.status, this.compact = false});

  (Color, Color) get _colors => switch (status) {
        JobStatus.received => (
            AppColors.textSecondary,
            const Color(0xFFEEF2F8)
          ),
        JobStatus.diagnosing => (AppColors.primary, AppColors.primarySoft),
        JobStatus.waitingApproval => (AppColors.warning, AppColors.warningSoft),
        JobStatus.repairing => (AppColors.primaryDark, AppColors.primarySoft),
        JobStatus.waitingPart => (AppColors.purple, AppColors.purpleSoft),
        JobStatus.ready => (AppColors.success, AppColors.successSoft),
        JobStatus.collected => (AppColors.teal, AppColors.tealSoft),
      };

  String get _label {
    if (!compact) return status.label;
    return switch (status) {
      JobStatus.waitingApproval => 'Approval',
      JobStatus.waitingPart => 'Part',
      _ => status.label,
    };
  }

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = _colors;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 10, vertical: 5),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: fg, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Flexible(
            child: Text(_label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
                style: TextStyle(
                    color: fg, fontWeight: FontWeight.w700, fontSize: 11.5)),
          ),
        ],
      ),
    );
  }
}
