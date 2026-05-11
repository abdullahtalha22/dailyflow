import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../theme/app_theme.dart';

class WeekViewScreen extends StatefulWidget {
  final DateTime focusedDate;
  final TimeOfDay? startTimeFilter;
  final TimeOfDay? endTimeFilter;
  final TaskCategory? categoryFilter;
  final TaskPriority? priorityFilter;
  final ValueChanged<DateTime> onDayTap;

  const WeekViewScreen({
    super.key,
    required this.focusedDate,
    required this.onDayTap,
    this.startTimeFilter,
    this.endTimeFilter,
    this.categoryFilter,
    this.priorityFilter,
  });

  @override
  State<WeekViewScreen> createState() => _WeekViewScreenState();
}

class _WeekViewScreenState extends State<WeekViewScreen> {
  late DateTime _weekStart;

  @override
  void initState() {
    super.initState();
    _weekStart = _getWeekStart(widget.focusedDate);
  }

  @override
  void didUpdateWidget(WeekViewScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusedDate != widget.focusedDate) {
      setState(() => _weekStart = _getWeekStart(widget.focusedDate));
    }
  }

  DateTime _getWeekStart(DateTime date) {
    // weekday: Mon=1 … Sat=6, Sun=7. We want Sunday as day-0 of the week.
    // Sun(7) → daysFromSunday=0, Mon(1) → 1, Tue(2) → 2 … Sat(6) → 6
    final daysFromSunday = date.weekday % 7;
    return DateTime(date.year, date.month, date.day)
        .subtract(Duration(days: daysFromSunday));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = context.watch<TaskProvider>();
    final days = List.generate(7, (i) => _weekStart.add(Duration(days: i)));
    final today = DateTime.now();

    return Column(
      children: [
        // ── Day header row ───────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.darkSurface : Colors.white,
            border: Border(
              bottom: BorderSide(
                color: isDark
                    ? AppTheme.darkBorder.withOpacity(0.6)
                    : const Color(0xFFEEECFF),
                width: 1,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.15 : 0.04),
                blurRadius: 8, offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: days.map((day) {
              final isToday = _isSameDay(day, today);
              final isWeekend = day.weekday == 6 || day.weekday == 7;
              return Expanded(
                child: GestureDetector(
                  onTap: () => widget.onDayTap(day),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _shortDay(day),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                          color: isWeekend
                              ? AppTheme.accentColor.withOpacity(0.75)
                              : (isDark ? Colors.white38 : Colors.grey[500]),
                        ),
                      ),
                      const SizedBox(height: 6),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 36, height: 36,
                        decoration: BoxDecoration(
                          gradient: isToday
                              ? const LinearGradient(
                            colors: AppTheme.todayGradient,
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                              : null,
                          color: isToday ? null : Colors.transparent,
                          shape: BoxShape.circle,
                          boxShadow: isToday
                              ? [
                            BoxShadow(
                              color: AppTheme.primaryColor.withOpacity(0.4),
                              blurRadius: 12, offset: const Offset(0, 4),
                            ),
                            BoxShadow(
                              color: AppTheme.secondaryColor.withOpacity(0.2),
                              blurRadius: 18, offset: const Offset(0, 6),
                            ),
                          ]
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            '${day.day}',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: isToday
                                  ? Colors.white
                                  : (isWeekend
                                  ? AppTheme.accentColor
                                  : (isDark ? Colors.white : const Color(0xFF1A1A2E))),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),

        // ── Task columns ────────────────────────────────────────────────
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(10, 14, 10, 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: days.map((day) {
                final tasks = provider.getTasksForDateFiltered(
                  day,
                  startFilter: widget.startTimeFilter,
                  endFilter: widget.endTimeFilter,
                  categoryFilter: widget.categoryFilter,
                  priorityFilter: widget.priorityFilter,
                );
                final isToday = _isSameDay(day, today);
                return Expanded(
                  child: GestureDetector(
                    onTap: () => widget.onDayTap(day),
                    child: _WeekDayColumn(
                      day: day,
                      tasks: tasks,
                      isToday: isToday,
                      isDark: isDark,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _shortDay(DateTime d) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[d.weekday - 1];
  }
}

class _WeekDayColumn extends StatelessWidget {
  final DateTime day;
  final List<Task> tasks;
  final bool isToday;
  final bool isDark;

  const _WeekDayColumn({
    required this.day,
    required this.tasks,
    required this.isToday,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    // Today column gets a subtle gradient background
    final todayBg = isDark
        ? AppTheme.primaryColor.withOpacity(0.07)
        : AppTheme.primaryColor.withOpacity(0.04);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      constraints: const BoxConstraints(minHeight: 80),
      decoration: BoxDecoration(
        color: isToday ? todayBg : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        border: isToday
            ? Border.all(
            color: AppTheme.primaryColor.withOpacity(0.18), width: 1)
            : null,
      ),
      child: tasks.isEmpty
          ? Container(
        height: 72,
        margin: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: isDark
              ? AppTheme.darkCard.withOpacity(0.5)
              : const Color(0xFFF8F7FF),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark
                ? AppTheme.darkBorder.withOpacity(0.4)
                : const Color(0xFFEEECFF),
            width: 1,
          ),
        ),
      )
          : Padding(
        padding: const EdgeInsets.all(3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: tasks
              .map((t) => _WeekTaskChip(task: t, isDark: isDark))
              .toList(),
        ),
      ),
    );
  }
}

class _WeekTaskChip extends StatelessWidget {
  final Task task;
  final bool isDark;

  const _WeekTaskChip({required this.task, required this.isDark});

  @override
  Widget build(BuildContext context) {
    // Flutter requires uniform border colors when borderRadius is used.
    // We simulate the left accent bar using a ClipRRect + Stack approach:
    // outer container has rounded corners + uniform border; inner row
    // has a coloured left strip painted via a separate child.
    return Container(
      margin: const EdgeInsets.only(bottom: 3),
      decoration: BoxDecoration(
        color: task.color.withOpacity(isDark ? 0.18 : 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: task.color.withOpacity(0.15),
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: task.color.withOpacity(isDark ? 0.12 : 0.08),
            blurRadius: 4, offset: const Offset(0, 2), spreadRadius: -1,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(7.5),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left accent bar
              Container(width: 2.5, color: task.color),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 5, 3, 5),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Colored dot + title on same line for narrow columns
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(top: 2, right: 3),
                            width: 5, height: 5,
                            decoration: BoxDecoration(
                              color: task.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              task.title,
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? Colors.white.withOpacity(0.9)
                                    : const Color(0xFF1A1A2E),
                                height: 1.2,
                                decoration:
                                task.isCompleted ? TextDecoration.lineThrough : null,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      if (task.startTime != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          task.startTime!.format(context),
                          style: TextStyle(
                            fontSize: 7.5,
                            color: isDark ? Colors.white38 : Colors.grey[500],
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

extension _ColorX on Color {
  Color _darken([double amount = 0.1]) {
    final hsl = HSLColor.fromColor(this);
    return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
  }
}