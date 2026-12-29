import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';

class SubjectCard extends StatelessWidget {
  final String subjectName;
  final int attended;
  final int totalClasses;
  final int dutyLeaves;
  final double targetPercentage;
  final VoidCallback? onEdit;
  final VoidCallback? onPresent;
  final VoidCallback? onAbsent;
  final VoidCallback? onDutyLeave;

  const SubjectCard({
    super.key,
    required this.subjectName,
    required this.attended,
    required this.totalClasses,
    required this.targetPercentage,
    this.dutyLeaves = 0,
    this.onEdit,
    this.onPresent,
    this.onAbsent,
    this.onDutyLeave,
  });

  /// Effective attended including duty leaves.
  int get _effectiveAttended => attended + dutyLeaves;

  double get _percentage =>
      totalClasses > 0 ? (_effectiveAttended / totalClasses) * 100 : 0;

  bool get _isAboveTarget => _percentage >= targetPercentage;

  /// How many classes you can bunk and still stay at/above target.
  int get _classesCanBunk {
    if (!_isAboveTarget || targetPercentage <= 0) return 0;
    final x = ((_effectiveAttended * 100 - targetPercentage * totalClasses) /
            targetPercentage)
        .floor();
    return x < 0 ? 0 : x;
  }

  /// How many more classes to attend to reach target.
  int get _classesNeeded {
    if (_isAboveTarget || targetPercentage >= 100) return 0;
    final x = ((targetPercentage * totalClasses - _effectiveAttended * 100) /
            (100 - targetPercentage))
        .ceil();
    return x < 0 ? 0 : x;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Row 1: Subject name + edit + DL + Percentage ──
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        subjectName,
                        style: const TextStyle(
                          color: AppColors.primaryText,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: onEdit,
                      child: const Icon(
                        Icons.edit_rounded,
                        color: AppColors.subtleText,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${_percentage.toStringAsFixed(1)}%',
                style: TextStyle(
                  color: _isAboveTarget
                      ? AppColors.primaryText
                      : AppColors.warningAmber,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // ── Row 2: Progress bar ──
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (_percentage / 100).clamp(0.0, 1.0),
              minHeight: 5,
              backgroundColor: AppColors.progressTrack,
              valueColor: AlwaysStoppedAnimation<Color>(
                _isAboveTarget
                    ? AppColors.primaryText
                    : AppColors.warningAmber,
              ),
            ),
          ),

          const SizedBox(height: 12),

          // ── Row 3: Classes count with DL info ──
          _buildAttendanceInfo(),

          const SizedBox(height: 8),

          // ── Row 4: Dynamic insight ──
          _buildInsight(),

          const SizedBox(height: 16),

          // ── Row 5: Action buttons ──
          Row(
            children: [
              Expanded(
                child: _ActionButton(
                  icon: Icons.check_rounded,
                  label: 'Present',
                  color: AppColors.presentGreen,
                  bgColor: AppColors.presentGreenDark,
                  onTap: onPresent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ActionButton(
                  icon: Icons.close_rounded,
                  label: 'Absent',
                  color: AppColors.absentRed,
                  bgColor: AppColors.absentRedDark,
                  onTap: onAbsent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: _ActionButton(
              icon: Icons.assignment_turned_in_rounded,
              label: 'Duty Leave',
              color: AppColors.scaffoldBg,
              bgColor: AppColors.primaryText,
              onTap: onDutyLeave,
            ),
          ),
        ],
      ),
    );
  }

  /// Shows "attended X/Y classes" and "DL=Z" if duty leaves exist.
  Widget _buildAttendanceInfo() {
    return Row(
      children: [
        Text(
          'attended $attended/$totalClasses classes',
          style: const TextStyle(
            color: AppColors.subtleText,
            fontSize: 13,
            fontWeight: FontWeight.w400,
          ),
        ),
        if (dutyLeaves > 0) ...[
          const SizedBox(width: 8),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.warningAmber.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              'DL=$dutyLeaves',
              style: const TextStyle(
                color: AppColors.warningAmber,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildInsight() {
    if (_isAboveTarget) {
      final bunkable = _classesCanBunk;
      return Row(
        children: [
          const Icon(Icons.shield_rounded, color: AppColors.safeGreen, size: 16),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              bunkable > 0
                  ? 'You can safely bunk $bunkable class${bunkable > 1 ? 'es' : ''}'
                  : 'Right at the edge — don\'t bunk!',
              style: TextStyle(
                color: bunkable > 0
                    ? AppColors.safeGreen
                    : AppColors.warningAmber,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      );
    } else {
      final needed = _classesNeeded;
      return Row(
        children: [
          const Icon(Icons.warning_amber_rounded,
              color: AppColors.warningAmber, size: 16),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              'Attend $needed more class${needed > 1 ? 'es' : ''} to reach ${targetPercentage.toStringAsFixed(0)}%',
              style: const TextStyle(
                color: AppColors.warningAmber,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      );
    }
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color bgColor;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.bgColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
