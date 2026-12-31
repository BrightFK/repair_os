import 'package:flutter/material.dart';
import '../data/models.dart';
import '../theme.dart';

class StatusChip extends StatelessWidget {
  final JobStatus status;
  final bool compact;
  const StatusChip({super.key, required this.status, this.compact = false});

  (Color fg, Color bg) _colors() {
    switch (status) {
      case JobStatus.received:
        return (AppColors.textSecondary, const Color(0xFFEEF1F6));
      case JobStatus.diagnosing:
        return (AppColors.primary, AppColors.primarySoft);
      case JobStatus.waitingApproval:
        return (AppColors.warning, AppColors.warningSoft);
      case JobStatus.repairing:
        return (AppColors.primary, AppColors.primarySoft);
      case JobStatus.waitingPart:
        return (AppColors.purple, AppColors.purpleSoft);
      case JobStatus.ready:
        return (AppColors.success, AppColors.successSoft);
      case JobStatus.collected:
        return (AppColors.teal, AppColors.tealSoft);
    }
  }

  String _label() {
    if (!compact) return status.label;
    switch (status) {
      case JobStatus.waitingApproval:
        return 'Approval';
      case JobStatus.waitingPart:
        return 'Part';
      default:
        return status.label;
    }
  }

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = _colors();
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              _label(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              softWrap: false,
              style: TextStyle(
                color: fg,
                fontWeight: FontWeight.w600,
                fontSize: 12,
                letterSpacing: 0.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
