import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../models/task.dart';
import '../theme/app_theme.dart';
import '../main.dart';
import 'day_detail_screen.dart';
import 'add_task_screen.dart';
import 'week_view_screen.dart';
import 'year_view_screen.dart';

enum CalendarViewType { month, week, year }

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});
  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen>
    with TickerProviderStateMixin {
  DateTime _focusedMonth = DateTime.now();
  DateTime _selectedDate = DateTime.now();
  CalendarViewType _currentView = CalendarViewType.month;

  TimeOfDay? _startTimeFilter;
  TimeOfDay? _endTimeFilter;
  TaskCategory? _categoryFilter;
  TaskPriority? _priorityFilter;

  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 1200);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  bool get _hasActiveFilters =>
      _startTimeFilter != null || _endTimeFilter != null ||
          _categoryFilter != null || _priorityFilter != null;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: Column(
        children: [
          _buildHeader(isDark),
          if (_hasActiveFilters) _buildActiveFiltersBar(isDark),
          Expanded(child: _buildCurrentView()),
        ],
      ),
      floatingActionButton: _buildFAB(),
    );
  }

  // ── Curved Header ──────────────────────────────────────────────────────────
  Widget _buildHeader(bool isDark) {
    final appState = MyCalendarApp.of(context);
    return DecoratedBox(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryColor.withOpacity(0.45),
              blurRadius: 28,
              offset: const Offset(0, 12),
              spreadRadius: -4,
            ),
            BoxShadow(
              color: AppTheme.secondaryColor.withOpacity(0.2),
              blurRadius: 40,
              offset: const Offset(0, 20),
              spreadRadius: -8,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(32),
            bottomRight: Radius.circular(32),
          ),
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF6C63FF), Color(0xFF9B59B6), Color(0xFFFF6584)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 12, 20),
                child: Column(
                  children: [
                    // Top row
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _pickMonth(context),
                            child: Row(
                              children: [
                                Text(
                                  _getTitle(),
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    letterSpacing: -0.5,
                                    shadows: [
                                      Shadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 2)),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.22),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.keyboard_arrow_down,
                                      color: Colors.white, size: 15),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Theme toggle
                        _glassIconBtn(
                          icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                          onTap: () => appState?.toggleTheme(),
                        ),
                        // Filter
                        Stack(
                          children: [
                            _glassIconBtn(
                              icon: Icons.tune_rounded,
                              onTap: () => _showFilterSheet(context),
                            ),
                            if (_hasActiveFilters)
                              Positioned(
                                right: 7, top: 7,
                                child: Container(
                                  width: 8, height: 8,
                                  decoration: const BoxDecoration(
                                    color: AppTheme.amberAccent, shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        _glassIconBtn(icon: Icons.chevron_left, onTap: _previousPeriod),
                        _glassIconBtn(icon: Icons.chevron_right, onTap: _nextPeriod),
                      ],
                    ),
                    const SizedBox(height: 14),
                    // View selector inside header
                    Row(
                      children: [
                        _headerViewTab('Month', CalendarViewType.month),
                        const SizedBox(width: 8),
                        _headerViewTab('Week', CalendarViewType.week),
                        const SizedBox(width: 8),
                        _headerViewTab('Year', CalendarViewType.year),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
    );
    }

  Widget _glassPill({required VoidCallback onTap, required Widget child}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.18),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
        ),
        child: child,
      ),
    );
  }

  Widget _glassIconBtn({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(left: 4),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  Widget _headerViewTab(String label, CalendarViewType type) {
    final isSelected = _currentView == type;
    return GestureDetector(
      onTap: () => setState(() => _currentView = type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isSelected ? Colors.white : Colors.white.withOpacity(0.25),
            width: 1,
          ),
          boxShadow: isSelected
              ? [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 8, offset: const Offset(0, 3))]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppTheme.primaryColor : Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  // ── Active Filters Bar ────────────────────────────────────────────────────
  Widget _buildActiveFiltersBar(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(isDark ? 0.12 : 0.06),
        border: Border(bottom: BorderSide(color: AppTheme.primaryColor.withOpacity(0.15))),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: AppTheme.headerGradient),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.filter_list, size: 11, color: Colors.white),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  if (_categoryFilter != null)
                    _filterChip(_categoryFilter!.name,
                            () => setState(() => _categoryFilter = null)),
                  if (_priorityFilter != null)
                    _filterChip('${_priorityFilter!.name} priority',
                            () => setState(() => _priorityFilter = null)),
                  if (_startTimeFilter != null)
                    _filterChip('From ${_formatTime(_startTimeFilter!)}',
                            () => setState(() => _startTimeFilter = null)),
                  if (_endTimeFilter != null)
                    _filterChip('To ${_formatTime(_endTimeFilter!)}',
                            () => setState(() => _endTimeFilter = null)),
                ],
              ),
            ),
          ),
          TextButton(
            onPressed: _clearFilters,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              foregroundColor: AppTheme.accentColor,
            ),
            child: const Text('Clear all',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label, VoidCallback onRemove) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.fromLTRB(10, 4, 6, 4),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: AppTheme.headerGradient),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: AppTheme.primaryColor.withOpacity(0.25), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w700)),
          const SizedBox(width: 4),
          GestureDetector(onTap: onRemove,
              child: const Icon(Icons.close, size: 12, color: Colors.white70)),
        ],
      ),
    );
  }

  // ── Views ─────────────────────────────────────────────────────────────────
  Widget _buildCurrentView() {
    switch (_currentView) {
      case CalendarViewType.month:
        return _buildMonthView();
      case CalendarViewType.week:
        return WeekViewScreen(
          focusedDate: _focusedMonth,
          startTimeFilter: _startTimeFilter,
          endTimeFilter: _endTimeFilter,
          categoryFilter: _categoryFilter,
          priorityFilter: _priorityFilter,
          onDayTap: _navigateToDayDetail,
        );
      case CalendarViewType.year:
        return YearViewScreen(
          year: _focusedMonth.year,
          onMonthTap: (month) => setState(() {
            _focusedMonth = month;
            _currentView = CalendarViewType.month;
          }),
        );
    }
  }

  Widget _buildMonthView() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        _buildDayHeaders(isDark),
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (page) {
              final now = DateTime.now();
              setState(() => _focusedMonth = DateTime(now.year, now.month + (page - 1200)));
            },
            itemBuilder: (context, page) {
              final now = DateTime.now();
              final month = DateTime(now.year, now.month + (page - 1200));
              return _MonthGrid(
                month: month,
                selectedDate: _selectedDate,
                startTimeFilter: _startTimeFilter,
                endTimeFilter: _endTimeFilter,
                categoryFilter: _categoryFilter,
                priorityFilter: _priorityFilter,
                onDateTap: (date) {
                  setState(() => _selectedDate = date);
                  _navigateToDayDetail(date);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDayHeaders(bool isDark) {
    const days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    return Container(
      color: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
      child: Row(
        children: days.map((d) => Expanded(
          child: Center(
            child: Text(d,
              style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.5,
                color: (d == 'Sun' || d == 'Sat')
                    ? AppTheme.accentColor.withOpacity(0.8)
                    : (isDark ? Colors.white38 : Colors.grey[500]),
              ),
            ),
          ),
        )).toList(),
      ),
    );
  }

  // ── FAB ───────────────────────────────────────────────────────────────────
  Widget _buildFAB() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: AppTheme.headerGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: AppTheme.primaryColor.withOpacity(0.5), blurRadius: 20, offset: const Offset(0, 8), spreadRadius: -2),
          BoxShadow(color: AppTheme.secondaryColor.withOpacity(0.3), blurRadius: 30, offset: const Offset(0, 12), spreadRadius: -6),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _openAddTask(context),
          child: const Padding(
            padding: EdgeInsets.all(16),
            child: Icon(Icons.add_rounded, color: Colors.white, size: 28),
          ),
        ),
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  String _getTitle() {
    const months = [
      'January','February','March','April','May','June',
      'July','August','September','October','November','December'
    ];
    if (_currentView == CalendarViewType.year) return '${_focusedMonth.year}';
    return '${months[_focusedMonth.month - 1]} ${_focusedMonth.year}';
  }

  void _navigateToDayDetail(DateTime date) {
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => DayDetailScreen(
        date: date,
        startTimeFilter: _startTimeFilter,
        endTimeFilter: _endTimeFilter,
        categoryFilter: _categoryFilter,
        priorityFilter: _priorityFilter,
      ),
    ));
  }

  void _openAddTask(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => AddTaskScreen(initialDate: _selectedDate),
    ));
  }

  void _goToToday() {
    final now = DateTime.now();
    setState(() { _focusedMonth = now; _selectedDate = now; });
    _pageController.jumpToPage(1200);
  }

  void _previousPeriod() {
    switch (_currentView) {
      case CalendarViewType.month:
        _pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
        break;
      case CalendarViewType.week:
        setState(() => _focusedMonth = _focusedMonth.subtract(const Duration(days: 7)));
        break;
      case CalendarViewType.year:
        setState(() => _focusedMonth = DateTime(_focusedMonth.year - 1, 1));
        break;
    }
  }

  void _nextPeriod() {
    switch (_currentView) {
      case CalendarViewType.month:
        _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
        break;
      case CalendarViewType.week:
        setState(() => _focusedMonth = _focusedMonth.add(const Duration(days: 7)));
        break;
      case CalendarViewType.year:
        setState(() => _focusedMonth = DateTime(_focusedMonth.year + 1, 1));
        break;
    }
  }

  void _clearFilters() {
    setState(() {
      _startTimeFilter = null; _endTimeFilter = null;
      _categoryFilter = null; _priorityFilter = null;
    });
  }

  Future<void> _pickMonth(BuildContext context) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppTheme.darkCard : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => _MonthYearPicker(
        initialDate: _focusedMonth,
        onSelected: (date) {
          Navigator.pop(ctx);
          final now = DateTime.now();
          final diff = (date.year - now.year) * 12 + (date.month - now.month);
          setState(() => _focusedMonth = date);
          _pageController.jumpToPage(1200 + diff);
        },
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppTheme.darkCard : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => _FilterSheet(
        startTime: _startTimeFilter,
        endTime: _endTimeFilter,
        category: _categoryFilter,
        priority: _priorityFilter,
        onApply: (start, end, cat, pri) {
          Navigator.pop(ctx);
          setState(() {
            _startTimeFilter = start; _endTimeFilter = end;
            _categoryFilter = cat; _priorityFilter = pri;
          });
        },
        onClear: () { Navigator.pop(ctx); _clearFilters(); },
      ),
    );
  }

  String _formatTime(TimeOfDay t) {
    final h = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m ${t.period == DayPeriod.am ? 'AM' : 'PM'}';
  }
}

// ─── Month Grid ───────────────────────────────────────────────────────────────
class _MonthGrid extends StatelessWidget {
  final DateTime month;
  final DateTime selectedDate;
  final TimeOfDay? startTimeFilter;
  final TimeOfDay? endTimeFilter;
  final TaskCategory? categoryFilter;
  final TaskPriority? priorityFilter;
  final ValueChanged<DateTime> onDateTap;

  const _MonthGrid({
    required this.month, required this.selectedDate, required this.onDateTap,
    this.startTimeFilter, this.endTimeFilter, this.categoryFilter, this.priorityFilter,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = context.watch<TaskProvider>();
    final firstDay = DateTime(month.year, month.month, 1);
    final lastDay = DateTime(month.year, month.month + 1, 0);
    final startOffset = firstDay.weekday % 7;
    final rows = ((startOffset + lastDay.day) / 7).ceil();
    final today = DateTime.now();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
      child: Column(
        children: List.generate(rows, (row) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: List.generate(7, (col) {
                final dayNum = row * 7 + col - startOffset + 1;
                if (dayNum < 1 || dayNum > lastDay.day) {
                  return const Expanded(child: SizedBox());
                }
                final date = DateTime(month.year, month.month, dayNum);
                final isToday = date.year == today.year && date.month == today.month && date.day == today.day;
                final isSelected = date.year == selectedDate.year && date.month == selectedDate.month && date.day == selectedDate.day;
                final isWeekend = date.weekday == 6 || date.weekday == 7;
                final tasks = provider.getTasksForDateFiltered(date,
                    startFilter: startTimeFilter, endFilter: endTimeFilter,
                    categoryFilter: categoryFilter, priorityFilter: priorityFilter);
                return Expanded(
                  child: GestureDetector(
                    onTap: () => onDateTap(date),
                    child: _DayCell(
                      day: dayNum, tasks: tasks, isToday: isToday,
                      isSelected: isSelected, isWeekend: isWeekend, isDark: isDark,
                    ),
                  ),
                );
              }),
            ),
          );
        }),
      ),
    );
  }
}

// ─── Day Cell ─────────────────────────────────────────────────────────────────
class _DayCell extends StatelessWidget {
  final int day;
  final List<Task> tasks;
  final bool isToday, isSelected, isWeekend, isDark;

  const _DayCell({
    required this.day, required this.tasks, required this.isToday,
    required this.isSelected, required this.isWeekend, required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final cellBg = isDark
        ? (isSelected && !isToday ? AppTheme.primaryColor.withOpacity(0.14) : AppTheme.darkCard)
        : (isSelected && !isToday ? AppTheme.primaryColor.withOpacity(0.07) : Colors.white);

    return Container(
      margin: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: isToday ? null : cellBg,
        gradient: isToday
            ? const LinearGradient(
            colors: [Color(0xFF6C63FF), Color(0xFFFF6584)],
            begin: Alignment.topLeft, end: Alignment.bottomRight)
            : null,
        borderRadius: BorderRadius.circular(16),
        border: isToday
            ? null
            : Border.all(
          color: isSelected
              ? AppTheme.primaryColor.withOpacity(0.5)
              : (isDark ? AppTheme.darkBorder : const Color(0xFFE8E6FF)),
          width: isSelected ? 1.5 : 1,
        ),
        boxShadow: isToday
            ? [
          BoxShadow(color: AppTheme.primaryColor.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 4)),
          BoxShadow(color: AppTheme.secondaryColor.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 6)),
        ]
            : isSelected
            ? [BoxShadow(color: AppTheme.primaryColor.withOpacity(0.15), blurRadius: 8, offset: const Offset(0, 3))]
            : [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.2 : 0.04), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 6, 4, 2),
            child: Text(
              '$day',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: isToday
                    ? Colors.white
                    : isWeekend
                    ? (isDark ? AppTheme.accentColor : AppTheme.accentColor.withOpacity(0.85))
                    : (isDark ? Colors.white70 : const Color(0xFF2D2A55)),
              ),
            ),
          ),
          if (tasks.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(3, 0, 3, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: tasks.map((t) => _TaskChip(task: t, isDark: isDark, onToday: isToday)).toList(),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Task Chip ────────────────────────────────────────────────────────────────
class _TaskChip extends StatelessWidget {
  final Task task;
  final bool isDark, onToday;
  const _TaskChip({required this.task, required this.isDark, this.onToday = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: onToday
            ? Colors.white.withOpacity(0.25)
            : task.color.withOpacity(isDark ? 0.22 : 0.13),
        borderRadius: BorderRadius.circular(6),
        border: onToday
            ? Border.all(color: Colors.white.withOpacity(0.4), width: 1)
            : Border(left: BorderSide(color: task.color, width: 3)),
        boxShadow: [
          BoxShadow(color: task.color.withOpacity(0.15), blurRadius: 4, offset: const Offset(0, 1)),
        ],
      ),
      child: Text(
        task.title,
        style: TextStyle(
          fontSize: 9, fontWeight: FontWeight.w600,
          color: onToday ? Colors.white : (isDark ? task.color.withOpacity(0.9) : task.color.darken(0.15)),
          decoration: task.isCompleted ? TextDecoration.lineThrough : null,
        ),
        softWrap: true, overflow: TextOverflow.visible,
      ),
    );
  }
}

// ─── Month/Year Picker ────────────────────────────────────────────────────────
class _MonthYearPicker extends StatefulWidget {
  final DateTime initialDate;
  final ValueChanged<DateTime> onSelected;
  const _MonthYearPicker({required this.initialDate, required this.onSelected});
  @override
  State<_MonthYearPicker> createState() => _MonthYearPickerState();
}

class _MonthYearPickerState extends State<_MonthYearPicker> {
  late int _year, _month;
  @override
  void initState() {
    super.initState();
    _year = widget.initialDate.year;
    _month = widget.initialDate.month;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const names = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A2E);

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40, height: 4,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: AppTheme.headerGradient),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _navBtn(Icons.chevron_left, () => setState(() => _year--)),
              const SizedBox(width: 16),
              Text('$_year', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: textColor)),
              const SizedBox(width: 16),
              _navBtn(Icons.chevron_right, () => setState(() => _year++)),
            ],
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true, crossAxisCount: 4, childAspectRatio: 2,
            mainAxisSpacing: 10, crossAxisSpacing: 10,
            children: List.generate(12, (i) {
              final sel = _month == i + 1;
              return GestureDetector(
                onTap: () => widget.onSelected(DateTime(_year, i + 1)),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  decoration: BoxDecoration(
                    gradient: sel ? const LinearGradient(colors: AppTheme.headerGradient) : null,
                    color: sel ? null : (isDark ? AppTheme.darkBorder : Colors.grey[100]),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: sel ? [BoxShadow(color: AppTheme.primaryColor.withOpacity(0.35), blurRadius: 8, offset: const Offset(0, 3))] : null,
                  ),
                  child: Center(
                    child: Text(names[i], style: TextStyle(
                      color: sel ? Colors.white : (isDark ? Colors.white60 : Colors.grey[700]),
                      fontWeight: FontWeight.w700, fontSize: 13,
                    )),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _navBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36, height: 36,
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: AppTheme.headerGradient),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}

// ─── Filter Sheet ─────────────────────────────────────────────────────────────
class _FilterSheet extends StatefulWidget {
  final TimeOfDay? startTime, endTime;
  final TaskCategory? category;
  final TaskPriority? priority;
  final Function(TimeOfDay?, TimeOfDay?, TaskCategory?, TaskPriority?) onApply;
  final VoidCallback onClear;

  const _FilterSheet({
    required this.startTime, required this.endTime,
    required this.category, required this.priority,
    required this.onApply, required this.onClear,
  });

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  TimeOfDay? _start, _end;
  TaskCategory? _category;
  TaskPriority? _priority;

  @override
  void initState() {
    super.initState();
    _start = widget.startTime; _end = widget.endTime;
    _category = widget.category; _priority = widget.priority;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A2E);
    final labelColor = isDark ? Colors.white54 : Colors.grey[500]!;

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 20, 24, MediaQuery.of(context).viewInsets.bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Container(width: 40, height: 4,
              decoration: BoxDecoration(gradient: const LinearGradient(colors: AppTheme.headerGradient), borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 20),
          Row(children: [
            Text('Filter Tasks', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: textColor)),
            const Spacer(),
            TextButton(onPressed: widget.onClear,
                child: const Text('Clear All', style: TextStyle(color: AppTheme.accentColor, fontWeight: FontWeight.w700))),
          ]),
          const SizedBox(height: 16),
          Text('TIME RANGE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1, color: labelColor)),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: _TimeTile(label: 'From', time: _start, isDark: isDark,
                onPick: (t) async {
                  final p = await showTimePicker(context: context, initialTime: t ?? const TimeOfDay(hour: 8, minute: 0));
                  if (p != null) setState(() => _start = p);
                })),
            const SizedBox(width: 12),
            Expanded(child: _TimeTile(label: 'To', time: _end, isDark: isDark,
                onPick: (t) async {
                  final p = await showTimePicker(context: context, initialTime: t ?? const TimeOfDay(hour: 18, minute: 0));
                  if (p != null) setState(() => _end = p);
                })),
          ]),
          const SizedBox(height: 16),
          Text('CATEGORY', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1, color: labelColor)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8, runSpacing: 8,
            children: TaskCategory.values.map((cat) {
              final sel = _category == cat;
              return GestureDetector(
                onTap: () => setState(() => _category = sel ? null : cat),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: sel ? const LinearGradient(colors: AppTheme.headerGradient) : null,
                    color: sel ? null : (isDark ? AppTheme.darkBorder : Colors.grey[100]),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: sel ? [BoxShadow(color: AppTheme.primaryColor.withOpacity(0.3), blurRadius: 6, offset: const Offset(0, 2))] : null,
                  ),
                  child: Text(cat.name[0].toUpperCase() + cat.name.substring(1),
                      style: TextStyle(color: sel ? Colors.white : (isDark ? Colors.white60 : Colors.grey[700]),
                          fontWeight: FontWeight.w600, fontSize: 13)),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Text('PRIORITY', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1, color: labelColor)),
          const SizedBox(height: 10),
          Row(
            children: TaskPriority.values.map((pri) {
              final sel = _priority == pri;
              final c = {TaskPriority.low: Colors.green, TaskPriority.medium: Colors.orange, TaskPriority.high: Colors.red}[pri]!;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => setState(() => _priority = sel ? null : pri),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: sel ? c : c.withOpacity(isDark ? 0.15 : 0.1),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: sel ? [BoxShadow(color: c.withOpacity(0.3), blurRadius: 6, offset: const Offset(0, 2))] : null,
                    ),
                    child: Text(pri.name[0].toUpperCase() + pri.name.substring(1),
                        style: TextStyle(color: sel ? Colors.white : c, fontWeight: FontWeight.w700, fontSize: 13)),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: AppTheme.headerGradient),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: AppTheme.primaryColor.withOpacity(0.4), blurRadius: 14, offset: const Offset(0, 5)),
              ],
            ),
            child: Material(
              color: Colors.transparent, borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => widget.onApply(_start, _end, _category, _priority),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: Text('Apply Filters',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15))),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeTile extends StatelessWidget {
  final String label;
  final TimeOfDay? time;
  final bool isDark;
  final Function(TimeOfDay?) onPick;
  const _TimeTile({required this.label, required this.time, required this.isDark, required this.onPick});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onPick(time),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: time != null ? AppTheme.primaryColor.withOpacity(isDark ? 0.15 : 0.07) : (isDark ? AppTheme.darkBorder : Colors.grey[50]),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: time != null ? AppTheme.primaryColor.withOpacity(0.5) : (isDark ? AppTheme.darkBorder : Colors.grey[200]!),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.access_time_rounded, size: 17,
                color: time != null ? AppTheme.primaryColor : (isDark ? Colors.white38 : Colors.grey[400])),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 10, color: isDark ? Colors.white38 : Colors.grey[500], fontWeight: FontWeight.w600)),
                Text(time?.format(context) ?? 'Any time',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                        color: time != null ? AppTheme.primaryColor : (isDark ? Colors.white54 : Colors.grey[500]))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

extension ColorX on Color {
  Color darken([double amount = 0.2]) {
    final hsl = HSLColor.fromColor(this);
    return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
  }
}