import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../theme/app_theme.dart';
import '../../providers/attendance_provider.dart';
import '../../providers/timetable_provider.dart';
import '../calendar/calendar_screen.dart';
import '../duty_leave/duty_leave_log_screen.dart';
import 'widgets/attendance_header.dart';
import 'widgets/subject_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer<AttendanceProvider>(
          builder: (context, provider, _) {
            return CustomScrollView(
              slivers: [
                // ── App Title ──
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 4, 4),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.local_fire_department_rounded,
                          color: AppColors.primaryText,
                          size: 26,
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Dead Bunkers Society',
                            style: TextStyle(
                              color: AppColors.primaryText,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                        // Duty Leave Log button
                        IconButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const DutyLeaveLogScreen(),
                              ),
                            );
                          },
                          icon: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.transparent,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                  color: AppColors.primaryText, width: 1.5),
                            ),
                            child: const Text(
                              'DL',
                              style: TextStyle(
                                color: AppColors.primaryText,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          tooltip: 'Duty Leave Log',
                        ),
                        // Calendar button
                        IconButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const CalendarScreen(),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.calendar_month_rounded,
                            color: AppColors.secondaryText,
                            size: 22,
                          ),
                          tooltip: 'Attendance History',
                        ),
                        // More menu
                        PopupMenuButton<String>(
                          icon: const Icon(
                            Icons.more_vert_rounded,
                            color: AppColors.secondaryText,
                            size: 22,
                          ),
                          color: AppColors.cardBgElevated,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: const BorderSide(color: AppColors.divider),
                          ),
                          onSelected: (value) {
                            if (value == 'target') {
                              _showTargetEditor(context, provider);
                            } else if (value == 'about') {
                              _showAboutDialog(context);
                            } else if (value == 'reset') {
                              _showResetConfirmation(context, provider);
                            }
                          },
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: 'target',
                              child: Row(
                                children: [
                                  const Icon(Icons.flag_rounded,
                                      color: AppColors.secondaryText,
                                      size: 18),
                                  const SizedBox(width: 10),
                                  Text(
                                    'Target: ${provider.targetPercentage.toStringAsFixed(0)}%',
                                    style: const TextStyle(
                                        color: AppColors.primaryText),
                                  ),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'about',
                              child: Row(
                                children: [
                                  Icon(Icons.info_outline_rounded,
                                      color: AppColors.secondaryText, size: 18),
                                  SizedBox(width: 10),
                                  Text(
                                    'About',
                                    style: TextStyle(
                                        color: AppColors.primaryText),
                                  ),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'reset',
                              child: Row(
                                children: [
                                  Icon(Icons.restart_alt_rounded,
                                      color: AppColors.absentRed, size: 18),
                                  SizedBox(width: 10),
                                  Text(
                                    'Reset All Data',
                                    style:
                                        TextStyle(color: AppColors.absentRed),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // ── Overall Attendance Header ──
                SliverToBoxAdapter(
                  child: AttendanceHeader(
                    percentage: provider.overallPercentage,
                    totalPresent: provider.totalPresent,
                    totalClasses: provider.totalClasses,
                    totalDutyLeaves: provider.totalDutyLeaves,
                  ),
                ),

                // ── Section label + Add button ──
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'SUBJECTS',
                          style: TextStyle(
                            color: AppColors.subtleText,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 2.0,
                          ),
                        ),
                        GestureDetector(
                          onTap: () =>
                              _showAddSubjectSheet(context, provider),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.cardBgElevated,
                              borderRadius: BorderRadius.circular(16),
                              border:
                                  Border.all(color: AppColors.divider),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.add_rounded,
                                    color: AppColors.secondaryText,
                                    size: 16),
                                SizedBox(width: 4),
                                Text(
                                  'Add',
                                  style: TextStyle(
                                    color: AppColors.secondaryText,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ── Subject Cards ──
                provider.subjects.isEmpty
                    ? SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(
                                Icons.school_rounded,
                                color: AppColors.subtleText,
                                size: 56,
                              ),
                              SizedBox(height: 16),
                              Text(
                                'No subjects yet',
                                style: TextStyle(
                                  color: AppColors.secondaryText,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Tap + Add to get started',
                                style: TextStyle(
                                  color: AppColors.subtleText,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final subject = provider.subjects[index];
                            return Dismissible(
                              key: ValueKey(subject.id),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                alignment: Alignment.centerRight,
                                margin: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 6),
                                padding: const EdgeInsets.only(right: 24),
                                decoration: BoxDecoration(
                                  color: AppColors.absentRedDark,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Icon(Icons.delete_rounded,
                                    color: AppColors.absentRed),
                              ),
                              confirmDismiss: (_) async {
                                return await _showDeleteConfirmation(
                                    context, subject.name);
                              },
                              onDismissed: (_) {
                                provider.removeSubject(subject.id);
                              },
                              child: SubjectCard(
                                subjectName: subject.name,
                                attended: subject.attended,
                                totalClasses: subject.total,
                                dutyLeaves: subject.dutyLeaves,
                                targetPercentage: provider.targetPercentage,
                                onEdit: () => _showEditSubjectSheet(
                                  context,
                                  provider,
                                  subject.id,
                                  subject.name,
                                  subject.attended,
                                  subject.total,
                                ),
                                onDutyLeave: () => _showDutyLeaveDialog(
                                  context,
                                  provider,
                                  subject.id,
                                  subject.name,
                                ),
                                onPresent: () {
                                  provider.markPresent(subject.id);
                                  _showUndoSnackbar(
                                    context,
                                    provider,
                                    '${subject.name} — marked present',
                                  );
                                },
                                onAbsent: () {
                                  provider.markAbsent(subject.id);
                                  _showUndoSnackbar(
                                    context,
                                    provider,
                                    '${subject.name} — marked absent',
                                  );
                                },
                              ),
                            );
                          },
                          childCount: provider.subjects.length,
                        ),
                      ),

                // ── Bottom padding ──
                const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
              ],
            );
          },
        ),
      ),
    );
  }

  void _showUndoSnackbar(
      BuildContext context, AttendanceProvider provider, String message) {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    scaffoldMessenger.hideCurrentSnackBar();
    scaffoldMessenger.showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: AppColors.primaryText),
        ),
        backgroundColor: AppColors.cardBgElevated,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.divider),
        ),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'UNDO',
          textColor: AppColors.warningAmber,
          onPressed: () {
            provider.undo();
            scaffoldMessenger.hideCurrentSnackBar();
          },
        ),
      ),
    );
    // Force dismiss on Web where actions prevent auto-dismissal
    Future.delayed(const Duration(seconds: 5), () {
      if (context.mounted) scaffoldMessenger.hideCurrentSnackBar();
    });
  }

  void _showTargetEditor(
      BuildContext context, AttendanceProvider provider) {
    final controller = TextEditingController(
        text: provider.targetPercentage.toStringAsFixed(0));

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBgElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
              24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Attendance Target',
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Set the minimum attendance percentage you want to maintain.',
                style: TextStyle(color: AppColors.subtleText, fontSize: 14),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                autofocus: true,
                style: const TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
                decoration: InputDecoration(
                  suffixText: '%',
                  suffixStyle: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                  hintText: '75',
                  filled: true,
                  fillColor: AppColors.cardBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: AppColors.accent, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final value =
                        double.tryParse(controller.text)?.clamp(1, 100);
                    if (value != null) {
                      provider.updateTarget(value.toDouble());
                    }
                    Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryText,
                    foregroundColor: AppColors.scaffoldBg,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Update Target',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAddSubjectSheet(
      BuildContext context, AttendanceProvider provider) {
    final controller = TextEditingController();

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBgElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
              24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Add Subject',
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: controller,
                autofocus: true,
                style: const TextStyle(
                    color: AppColors.primaryText, fontSize: 16),
                decoration: const InputDecoration(
                  labelText: 'Subject Name',
                  hintText: 'e.g. Linear Algebra',
                  prefixIcon: Icon(Icons.book_rounded,
                      color: AppColors.subtleText),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final name = controller.text.trim();
                    if (name.isNotEmpty) {
                      provider.addSubject(name);
                      Navigator.pop(ctx);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryText,
                    foregroundColor: AppColors.scaffoldBg,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Add Subject',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<bool?> _showDeleteConfirmation(
      BuildContext context, String subjectName) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.cardBgElevated,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.divider),
          ),
          title: const Text(
            'Delete Subject',
            style: TextStyle(
                color: AppColors.primaryText, fontWeight: FontWeight.w700),
          ),
          content: Text(
            'Remove "$subjectName" and all its attendance data?',
            style: const TextStyle(color: AppColors.secondaryText),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.secondaryText),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text(
                'Delete',
                style: TextStyle(
                    color: AppColors.absentRed, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showResetConfirmation(
      BuildContext context, AttendanceProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.cardBgElevated,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.divider),
          ),
          title: const Text(
            'Reset All Data',
            style: TextStyle(
                color: AppColors.absentRed, fontWeight: FontWeight.w700),
          ),
          content: const Text(
            'This will erase ALL attendance data, subjects, timetable, and duty leaves. This action cannot be undone.',
            style: TextStyle(color: AppColors.secondaryText),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.secondaryText),
              ),
            ),
            TextButton(
              onPressed: () {
                provider.resetAll();
                // Also reset the timetable
                context.read<TimetableProvider>().resetAll();
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('All data has been reset',
                        style: TextStyle(color: AppColors.primaryText)),
                    backgroundColor: AppColors.cardBgElevated,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
              },
              child: const Text(
                'Reset Everything',
                style: TextStyle(
                    color: AppColors.absentRed, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showDutyLeaveDialog(
    BuildContext context,
    AttendanceProvider provider,
    String subjectId,
    String subjectName,
  ) {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.cardBgElevated,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.divider),
          ),
          title: const Text(
            'Duty Leave',
            style: TextStyle(
                color: AppColors.primaryText, fontWeight: FontWeight.w700),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                subjectName,
                style: const TextStyle(
                  color: AppColors.warningAmber,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'This adds 1 duty leave (counts as attended for percentage).',
                style:
                    TextStyle(color: AppColors.subtleText, fontSize: 13),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: reasonController,
                style: const TextStyle(
                    color: AppColors.primaryText, fontSize: 14),
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Reason (optional)',
                  hintText: 'e.g. Tech fest, cultural event...',
                  prefixIcon: Icon(Icons.event_note_rounded,
                      color: AppColors.subtleText),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.secondaryText),
              ),
            ),
            TextButton(
              onPressed: () {
                provider.addDutyLeave(
                  subjectId,
                  reasonController.text.trim(),
                );
                Navigator.pop(ctx);
                final scaffoldMessenger = ScaffoldMessenger.of(context);
                scaffoldMessenger.hideCurrentSnackBar();
                scaffoldMessenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      '$subjectName — duty leave added',
                      style:
                          const TextStyle(color: AppColors.primaryText),
                    ),
                    backgroundColor: AppColors.cardBgElevated,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: AppColors.divider),
                    ),
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    duration: const Duration(seconds: 5),
                  ),
                );
                Future.delayed(const Duration(seconds: 5), () {
                  if (context.mounted) scaffoldMessenger.hideCurrentSnackBar();
                });
              },
              child: const Text(
                'Submit',
                style: TextStyle(
                    color: AppColors.warningAmber,
                    fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showEditSubjectSheet(
    BuildContext context,
    AttendanceProvider provider,
    String subjectId,
    String subjectName,
    int currentAttended,
    int currentTotal,
  ) {
    final nameController = TextEditingController(text: subjectName);
    final attendedController =
        TextEditingController(text: currentAttended.toString());
    final totalController =
        TextEditingController(text: currentTotal.toString());

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBgElevated,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
              24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Edit Subject',
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 20),
              // Subject name field
              TextField(
                controller: nameController,
                style: const TextStyle(
                    color: AppColors.primaryText, fontSize: 16),
                decoration: const InputDecoration(
                  labelText: 'Subject Name',
                  prefixIcon: Icon(Icons.book_rounded,
                      color: AppColors.subtleText),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: attendedController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(
                          color: AppColors.primaryText, fontSize: 16),
                      decoration: const InputDecoration(
                        labelText: 'Attended',
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      controller: totalController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(
                          color: AppColors.primaryText, fontSize: 16),
                      decoration: const InputDecoration(
                        labelText: 'Total Classes',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final newName = nameController.text.trim();
                    final att = int.tryParse(attendedController.text) ?? 0;
                    final tot = int.tryParse(totalController.text) ?? 0;
                    if (newName.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('Subject name cannot be empty.',
                              style:
                                  TextStyle(color: AppColors.primaryText)),
                          backgroundColor: AppColors.absentRedDark,
                        ),
                      );
                      return;
                    }
                    if (tot >= att && tot >= 0 && att >= 0) {
                      if (newName != subjectName) {
                        provider.renameSubject(subjectId, newName);
                      }
                      provider.setAttendance(subjectId, att, tot);
                      Navigator.pop(ctx);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text(
                              'Total must be >= Attended and both >= 0.',
                              style:
                                  TextStyle(color: AppColors.primaryText)),
                          backgroundColor: AppColors.absentRedDark,
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryText,
                    foregroundColor: AppColors.scaffoldBg,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Save',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.cardBgElevated,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: AppColors.divider),
          ),
          contentPadding: const EdgeInsets.all(24),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.local_fire_department_rounded,
                color: AppColors.primaryText,
                size: 48,
              ),
              const SizedBox(height: 12),
              const Text(
                'Dead Bunkers Society',
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              const Text(
                'v2.0.0',
                style: TextStyle(
                  color: AppColors.subtleText,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.divider),
                ),
                child: const Text(
                  'Tech Stack: Flutter',
                  style: TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Why this app?',
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'I created this app for my own use and I was exploring Flutter for the first time. Also I coded this in Dead Poets Society themed because I want to dedicate this app to Mr. Keating.',
                style: TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 14,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              const Text(
                'Credits',
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              const Text(
                'I am the Santhosh Pandit of this app. Its all me!',
                style: TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              GestureDetector(
                onTap: () async {
                  final Uri emailUri = Uri(
                    scheme: 'mailto',
                    path: 'sreejithraj.dev@gmail.com',
                  );
                  if (await canLaunchUrl(emailUri)) {
                    await launchUrl(emailUri);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                  decoration: BoxDecoration(
                    color: AppColors.primaryText,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.mail_rounded, color: AppColors.scaffoldBg, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Contact Us',
                        style: TextStyle(
                          color: AppColors.scaffoldBg,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'Close',
                style: TextStyle(color: AppColors.secondaryText, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );
  }
}
