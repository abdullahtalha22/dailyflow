import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../theme/app_theme.dart';

class YearViewScreen extends StatelessWidget {
  final int year;
  final ValueChanged<DateTime> onMonthTap;

  const YearViewScreen({
    super.key,
    required this.year,
    required this.onMonthTap,
  });

  @override
  Widget build(BuildContext context) {
    const monthNames = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.95,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
      ),
      itemCount: 12,
      itemBuilder: (context, i) {
        final month = DateTime(year, i + 1);
        return GestureDetector(
          onTap: () => onMonthTap(month),
          child: _MiniMonth(month: month, monthName: monthNames[i]),
        );
      },
    );
  }
}

class _MiniMonth extends StatelessWidget {
  final DateTime month;
  final String monthName;

  const _MiniMonth({required this.month, required this.monthName});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = context.watch<TaskProvider>();
    final today = DateTime.now();
    final isCurrentMonth =
        month.year == today.year && month.month == today.month;

    final firstDay = DateTime(month.year, month.month, 1);
    final lastDay = DateTime(month.year, month.month + 1, 0);
    final startOffset = firstDay.weekday % 7;

    final cardBg = isDark ? AppTheme.darkCard : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A2E);
    final dayLabelColor = isDark ? Colors.white30 : Colors.grey[400]!;

    return Container(
      decoration: BoxDecoration(
        color: isCurrentMonth ? null : cardBg,
        gradient: isCurrentMonth
            ? LinearGradient(
          colors: [
            isDark
                ? AppTheme.primaryColor.withOpacity(0.18)
                : AppTheme.primaryColor.withOpacity(0.07),
            isDark
                ? AppTheme.secondaryColor.withOpacity(0.08)
                : AppTheme.secondaryColor.withOpacity(0.04),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        )
            : null,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isCurrentMonth
              ? AppTheme.primaryColor.withOpacity(isDark ? 0.5 : 0.4)
              : (isDark
              ? AppTheme.darkBorder
              : const Color(0xFFEEECFF)),
          width: isCurrentMonth ? 1.5 : 1,
        ),
        boxShadow: [
          // Main depth shadow
          BoxShadow(
            color: isCurrentMonth
                ? AppTheme.primaryColor.withOpacity(isDark ? 0.2 : 0.12)
                : Colors.black.withOpacity(isDark ? 0.22 : 0.06),
            blurRadius: isCurrentMonth ? 20 : 12,
            offset: const Offset(0, 6),
            spreadRadius: isCurrentMonth ? -2 : -3,
          ),
          // Subtle secondary glow for current month
          if (isCurrentMonth)
            BoxShadow(
              color: AppTheme.secondaryColor.withOpacity(isDark ? 0.12 : 0.08),
              blurRadius: 28,
              offset: const Offset(0, 10),
              spreadRadius: -5,
            ),
          // Top highlight for 3D feel
          BoxShadow(
            color: Colors.white.withOpacity(isDark ? 0.05 : 0.8),
            blurRadius: 0,
            offset: const Offset(0, -1),
            spreadRadius: 0,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Month header with gradient accent for current month
            isCurrentMonth
                ? Container(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: AppTheme.headerGradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      monthName,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        shadows: [
                          Shadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 1))
                        ],
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'NOW',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            )
                : Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
              child: Text(
                monthName,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                ),
              ),
            ),

            // Day labels
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                    .map((d) => Expanded(
                  child: Center(
                    child: Text(
                      d,
                      style: TextStyle(
                        fontSize: 8,
                        color: dayLabelColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ))
                    .toList(),
              ),
            ),
            const SizedBox(height: 4),

            // Days grid
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    childAspectRatio: 1,
                  ),
                  itemCount: startOffset + lastDay.day,
                  itemBuilder: (ctx, index) {
                    if (index < startOffset) {
                      return const SizedBox.shrink();
                    }
                    final day = index - startOffset + 1;
                    final date = DateTime(month.year, month.month, day);
                    final isToday = date.year == today.year &&
                        date.month == today.month &&
                        date.day == today.day;
                    final hasTasks = provider.hasTasksForDate(date);

                    return Container(
                      margin: const EdgeInsets.all(1),
                      decoration: BoxDecoration(
                        gradient: isToday
                            ? const LinearGradient(
                          colors: AppTheme.todayGradient,
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                            : null,
                        color: isToday
                            ? null
                            : hasTasks
                            ? AppTheme.primaryColor
                            .withOpacity(isDark ? 0.22 : 0.1)
                            : Colors.transparent,
                        shape: BoxShape.circle,
                        boxShadow: isToday
                            ? [
                          BoxShadow(
                            color: AppTheme.primaryColor.withOpacity(0.4),
                            blurRadius: 6, offset: const Offset(0, 2),
                          ),
                        ]
                            : hasTasks
                            ? [
                          BoxShadow(
                            color: AppTheme.primaryColor.withOpacity(0.2),
                            blurRadius: 3, offset: const Offset(0, 1),
                          ),
                        ]
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          '$day',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight:
                            isToday || hasTasks ? FontWeight.w800 : FontWeight.w500,
                            color: isToday
                                ? Colors.white
                                : hasTasks
                                ? AppTheme.primaryColor
                                : (isDark
                                ? Colors.white.withOpacity(0.45)
                                : Colors.grey[500]),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Task count pill at bottom for months with tasks
            _MonthTaskCount(month: month, isDark: isDark),
          ],
        ),
      ),
    );
  }
}

class _MonthTaskCount extends StatelessWidget {
  final DateTime month;
  final bool isDark;

  const _MonthTaskCount({required this.month, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    // Count tasks for the whole month
    int taskCount = 0;
    final lastDay = DateTime(month.year, month.month + 1, 0).day;
    for (int d = 1; d <= lastDay; d++) {
      taskCount +=
          provider.getTasksForDate(DateTime(month.year, month.month, d)).length;
    }

    if (taskCount == 0) return const SizedBox(height: 10);

    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 2, 10, 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: AppTheme.headerGradient),
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryColor.withOpacity(0.3),
              blurRadius: 6, offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.task_alt_rounded, size: 9, color: Colors.white),
            const SizedBox(width: 4),
            Text(
              '$taskCount task${taskCount == 1 ? '' : 's'}',
              style: const TextStyle(
                  fontSize: 9, fontWeight: FontWeight.w800, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}