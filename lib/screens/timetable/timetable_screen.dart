import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../models/subject.dart';
import '../../providers/timetable_provider.dart';

class TimetableScreen extends StatefulWidget {
  const TimetableScreen({super.key});

  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  static const List<String> _days = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat',
  ];

  int _selectedDay = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer<TimetableProvider>(
          builder: (context, provider, _) {
            final slots = provider.slotsForDay(_selectedDay);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header ──
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 20, 20, 16),
                  child: Text(
                    'TIMETABLE',
                    style: TextStyle(
                      color: AppColors.primaryText,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),

                // ── Day Selector ──
                SizedBox(
                  height: 48,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _days.length,
                    itemBuilder: (context, index) {
                      final isSelected = index == _selectedDay;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedDay = index),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOut,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primaryText
                                  : AppColors.cardBg,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primaryText
                                    : AppColors.divider,
                              ),
                            ),
                            child: Text(
                              _days[index],
                              style: TextStyle(
                                color: isSelected
                                    ? AppColors.scaffoldBg
                                    : AppColors.secondaryText,
                                fontSize: 14,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 16),

                // ── Slots Count ──
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    '${slots.length} class${slots.length != 1 ? 'es' : ''} on ${_days[_selectedDay]}day',
                    style: const TextStyle(
                      color: AppColors.subtleText,
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // ── Class Slots ──
                Expanded(
                  child: slots.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: slots.length,
                          itemBuilder: (context, index) {
                            return _SlotCard(
                              slot: slots[index],
                              index: index,
                              isLast: index == slots.length - 1,
                              onEdit: () =>
                                  _showEditSlotSheet(provider, index),
                              onDelete: () =>
                                  provider.removeSlot(_selectedDay, index),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddSlotSheet(
            context.read<TimetableProvider>()),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(
            Icons.event_busy_rounded,
            color: AppColors.subtleText,
            size: 56,
          ),
          SizedBox(height: 16),
          Text(
            'No classes scheduled',
            style: TextStyle(
              color: AppColors.secondaryText,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Tap + to add a class slot',
            style: TextStyle(
              color: AppColors.subtleText,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  void _showAddSlotSheet(TimetableProvider provider) {
    final timeController = TextEditingController();
    final subjectController = TextEditingController();

    _showSlotSheet(
      title: 'Add Class',
      timeController: timeController,
      subjectController: subjectController,
      actionLabel: 'Add',
      onAction: () {
        if (timeController.text.isNotEmpty &&
            subjectController.text.isNotEmpty) {
          provider.addSlot(
            _selectedDay,
            TimeSlot(
              time: timeController.text,
              subject: subjectController.text,
            ),
          );
          Navigator.pop(context);
        }
      },
    );
  }

  void _showEditSlotSheet(TimetableProvider provider, int index) {
    final slot = provider.slotsForDay(_selectedDay)[index];
    final timeController = TextEditingController(text: slot.time);
    final subjectController = TextEditingController(text: slot.subject);

    _showSlotSheet(
      title: 'Edit Class',
      timeController: timeController,
      subjectController: subjectController,
      actionLabel: 'Save',
      onAction: () {
        if (timeController.text.isNotEmpty &&
            subjectController.text.isNotEmpty) {
          provider.updateSlot(
            _selectedDay,
            index,
            TimeSlot(
              time: timeController.text,
              subject: subjectController.text,
            ),
          );
          Navigator.pop(context);
        }
      },
    );
  }

  void _showSlotSheet({
    required String title,
    required TextEditingController timeController,
    required TextEditingController subjectController,
    required String actionLabel,
    required VoidCallback onAction,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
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
              // Handle bar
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
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 20),

              // Time field
              TextField(
                controller: timeController,
                style: const TextStyle(
                    color: AppColors.primaryText, fontSize: 16),
                decoration: const InputDecoration(
                  labelText: 'Time',
                  hintText: 'e.g. 09:00 AM',
                  prefixIcon: Icon(Icons.access_time_rounded,
                      color: AppColors.subtleText),
                ),
              ),
              const SizedBox(height: 16),

              // Subject field
              TextField(
                controller: subjectController,
                style: const TextStyle(
                    color: AppColors.primaryText, fontSize: 16),
                decoration: const InputDecoration(
                  labelText: 'Subject',
                  hintText: 'e.g. Data Structures',
                  prefixIcon: Icon(Icons.book_rounded,
                      color: AppColors.subtleText),
                ),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onAction,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryText,
                    foregroundColor: AppColors.scaffoldBg,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    actionLabel,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SlotCard extends StatelessWidget {
  final TimeSlot slot;
  final int index;
  final bool isLast;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _SlotCard({
    required this.slot,
    required this.index,
    required this.isLast,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: IntrinsicHeight(
        child: Row(
          children: [
            // ── Timeline connector ──
            SizedBox(
              width: 40,
              child: Column(
                children: [
                  if (index > 0)
                    Container(
                      width: 1,
                      height: 12,
                      color: AppColors.divider,
                    ),
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: AppColors.primaryText,
                      shape: BoxShape.circle,
                      border:
                          Border.all(color: AppColors.scaffoldBg, width: 2),
                    ),
                  ),
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 1,
                        color: AppColors.divider,
                      ),
                    ),
                ],
              ),
            ),

            // ── Slot Card ──
            Expanded(
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.divider, width: 1),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            slot.time,
                            style: const TextStyle(
                              color: AppColors.subtleText,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            slot.subject,
                            style: const TextStyle(
                              color: AppColors.primaryText,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _IconBtn(
                          icon: Icons.edit_rounded,
                          onTap: onEdit,
                        ),
                        const SizedBox(width: 4),
                        _IconBtn(
                          icon: Icons.delete_outline_rounded,
                          onTap: onDelete,
                          color: AppColors.absentRed,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  const _IconBtn({
    required this.icon,
    required this.onTap,
    this.color = AppColors.subtleText,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, size: 18, color: color),
        ),
      ),
    );
  }
}
