import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../theme/app_theme.dart';
import 'add_task_screen.dart';

class DayDetailScreen extends StatefulWidget {
  final DateTime date;
  final TimeOfDay? startTimeFilter, endTimeFilter;
  final TaskCategory? categoryFilter;
  final TaskPriority? priorityFilter;

  const DayDetailScreen({
    super.key, required this.date,
    this.startTimeFilter, this.endTimeFilter,
    this.categoryFilter, this.priorityFilter,
  });

  @override
  State<DayDetailScreen> createState() => _DayDetailScreenState();
}

class _DayDetailScreenState extends State<DayDetailScreen> {
  TimeOfDay? _startFilter, _endFilter;
  TaskCategory? _categoryFilter;
  TaskPriority? _priorityFilter;
  bool _showCompleted = true;

  @override
  void initState() {
    super.initState();
    _startFilter = widget.startTimeFilter;
    _endFilter = widget.endTimeFilter;
    _categoryFilter = widget.categoryFilter;
    _priorityFilter = widget.priorityFilter;
  }

  bool get _hasFilters =>
      _startFilter != null || _endFilter != null ||
          _categoryFilter != null || _priorityFilter != null;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = context.watch<TaskProvider>();
    final tasks = provider.getTasksForDateFiltered(widget.date,
        startFilter: _startFilter, endFilter: _endFilter,
        categoryFilter: _categoryFilter, priorityFilter: _priorityFilter,
        showCompleted: _showCompleted);
    final allTasks = provider.getTasksForDate(widget.date);

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(context, allTasks, tasks, isDark),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
            sliver: tasks.isEmpty
                ? SliverFillRemaining(child: _buildEmpty(isDark))
                : _buildTaskSliver(tasks, provider, isDark),
          ),
        ],
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: AppTheme.headerGradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: AppTheme.primaryColor.withOpacity(0.5), blurRadius: 20, offset: const Offset(0, 8), spreadRadius: -2),
            BoxShadow(color: AppTheme.secondaryColor.withOpacity(0.25), blurRadius: 30, offset: const Offset(0, 12), spreadRadius: -6),
          ],
        ),
        child: Material(
          color: Colors.transparent, borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20), onTap: _addTask,
            child: const Padding(padding: EdgeInsets.all(16),
                child: Icon(Icons.add_rounded, color: Colors.white, size: 26)),
          ),
        ),
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context, List<Task> allTasks, List<Task> filtered, bool isDark) {
    final isToday = _isToday(widget.date);
    final done = allTasks.where((t) => t.isCompleted).length;
    final pending = allTasks.where((t) => !t.isCompleted).length;

    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      backgroundColor: AppTheme.primaryColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      leading: Padding(
        padding: const EdgeInsets.only(left: 8),
        child: _glassBtn(Icons.arrow_back_ios_new, () => Navigator.pop(context)),
      ),
      actions: [
        Stack(children: [
          _glassBtn(Icons.tune_rounded, _showFilterSheet),
          if (_hasFilters)
            Positioned(right: 8, top: 8,
                child: Container(width: 8, height: 8,
                    decoration: const BoxDecoration(color: AppTheme.amberAccent, shape: BoxShape.circle))),
        ]),
        _glassBtn(
          _showCompleted ? Icons.check_circle : Icons.check_circle_outline,
              () => setState(() => _showCompleted = !_showCompleted),
        ),
        const SizedBox(width: 8),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF6C63FF), Color(0xFF9B59B6), Color(0xFFFF6584)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(30),
              bottomRight: Radius.circular(30),
            ),
          ),
          child: Stack(
            children: [
              // Decorative circles for 3D depth
              Positioned(top: -30, right: -20,
                  child: Container(width: 130, height: 130,
                      decoration: BoxDecoration(shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.05)))),
              Positioned(bottom: 10, left: -30,
                  child: Container(width: 90, height: 90,
                      decoration: BoxDecoration(shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.05)))),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 56, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        isToday ? 'TODAY' : _weekdayName(widget.date).toUpperCase(),
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.75),
                          fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${widget.date.day} ${_monthName(widget.date.month)} ${widget.date.year}',
                        style: const TextStyle(
                          color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                          shadows: [Shadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 2))],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(children: [
                        _statPill(Icons.task_alt_rounded, '$done done', Colors.white.withOpacity(0.2)),
                        const SizedBox(width: 8),
                        _statPill(Icons.pending_actions_rounded, '$pending pending', Colors.white.withOpacity(0.2)),
                        if (_hasFilters) ...[ const SizedBox(width: 8),
                          _statPill(Icons.filter_list_rounded, '${filtered.length} shown',
                              AppTheme.amberAccent.withOpacity(0.7))],
                      ]),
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

  Widget _glassBtn(IconData icon, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.all(6),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
          ),
          child: Icon(icon, color: Colors.white, size: 18),
        ),
      ),
    );
  }

  Widget _statPill(IconData icon, String label, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg, borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: Colors.white, size: 13),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
      ]),
    );
  }

  Widget _buildEmpty(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100, height: 100,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [AppTheme.primaryColor.withOpacity(0.15), AppTheme.accentColor.withOpacity(0.1)]),
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: AppTheme.primaryColor.withOpacity(0.15), blurRadius: 20, offset: const Offset(0, 8))],
            ),
            child: Icon(Icons.event_available_rounded, size: 48, color: AppTheme.primaryColor.withOpacity(0.5)),
          ),
          const SizedBox(height: 20),
          Text(
            _hasFilters ? 'No tasks match filters' : 'No tasks for this day',
            style: TextStyle(fontSize: 16, color: isDark ? Colors.white54 : Colors.grey[500], fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(_hasFilters ? 'Try adjusting your filters' : 'Tap + to add your first task',
              style: TextStyle(fontSize: 13, color: isDark ? Colors.white38 : Colors.grey[400])),
          const SizedBox(height: 28),
          if (_hasFilters)
            OutlinedButton.icon(
              onPressed: _clearFilters,
              icon: const Icon(Icons.filter_list_off),
              label: const Text('Clear filters'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primaryColor,
                side: const BorderSide(color: AppTheme.primaryColor),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
            )
          else
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: AppTheme.headerGradient),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(color: AppTheme.primaryColor.withOpacity(0.35), blurRadius: 12, offset: const Offset(0, 5))],
              ),
              child: Material(
                color: Colors.transparent, borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14), onTap: _addTask,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 13),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.add_rounded, color: Colors.white, size: 18),
                      SizedBox(width: 6),
                      Text('Add a task', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                    ]),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTaskSliver(List<Task> tasks, TaskProvider provider, bool isDark) {
    final allDay = tasks.where((t) => t.startTime == null).toList();
    final timed = tasks.where((t) => t.startTime != null).toList();

    return SliverList(
      delegate: SliverChildListDelegate([
        if (allDay.isNotEmpty) ...[
          _sectionHeader('All Day', Icons.wb_sunny_outlined, isDark),
          ...allDay.map((t) => _TaskCard(
            task: t, isDark: isDark,
            onTap: () => _showTaskDetail(t),
            onToggle: () => provider.toggleTaskCompletion(t),
            onDelete: () => provider.deleteTask(t),
            onEdit: () => _editTask(t),
          )),
          const SizedBox(height: 8),
        ],
        if (timed.isNotEmpty) ...[
          _sectionHeader('Scheduled', Icons.schedule_rounded, isDark),
          ...timed.map((t) => _TaskCard(
            task: t, isDark: isDark,
            onTap: () => _showTaskDetail(t),
            onToggle: () => provider.toggleTaskCompletion(t),
            onDelete: () => provider.deleteTask(t),
            onEdit: () => _editTask(t),
          )),
        ],
      ]),
    );
  }

  Widget _sectionHeader(String title, IconData icon, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: AppTheme.headerGradient),
            borderRadius: BorderRadius.circular(8),
            boxShadow: [BoxShadow(color: AppTheme.primaryColor.withOpacity(0.3), blurRadius: 6, offset: const Offset(0, 2))],
          ),
          child: Icon(icon, size: 12, color: Colors.white),
        ),
        const SizedBox(width: 8),
        Text(title.toUpperCase(),
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800,
                color: isDark ? Colors.white54 : Colors.grey[500], letterSpacing: 1.2)),
      ]),
    );
  }

  void _addTask() => Navigator.push(context, MaterialPageRoute(
      builder: (_) => AddTaskScreen(initialDate: widget.date)));

  void _editTask(Task task) => Navigator.push(context, MaterialPageRoute(
      builder: (_) => AddTaskScreen(initialDate: widget.date, task: task)));

  void _showTaskDetail(Task task) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppTheme.darkCard : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => _TaskDetailSheet(task: task),
    );
  }

  void _showFilterSheet() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppTheme.darkCard : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => _DayFilterSheet(
        startTime: _startFilter, endTime: _endFilter,
        category: _categoryFilter, priority: _priorityFilter,
        onApply: (s, e, c, p) {
          Navigator.pop(ctx);
          setState(() { _startFilter = s; _endFilter = e; _categoryFilter = c; _priorityFilter = p; });
        },
        onClear: () { Navigator.pop(ctx); _clearFilters(); },
      ),
    );
  }

  void _clearFilters() => setState(() {
    _startFilter = null; _endFilter = null; _categoryFilter = null; _priorityFilter = null;
  });

  bool _isToday(DateTime d) {
    final n = DateTime.now();
    return d.year == n.year && d.month == n.month && d.day == n.day;
  }

  String _weekdayName(DateTime d) {
    const days = ['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'];
    return days[d.weekday - 1];
  }

  String _monthName(int m) {
    const months = ['January','February','March','April','May','June','July','August','September','October','November','December'];
    return months[m - 1];
  }
}

// ─── Task Card — 3D look ──────────────────────────────────────────────────────
class _TaskCard extends StatelessWidget {
  final Task task;
  final bool isDark;
  final VoidCallback onTap, onToggle, onDelete, onEdit;

  const _TaskCard({
    required this.task, required this.isDark,
    required this.onTap, required this.onToggle,
    required this.onDelete, required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? AppTheme.darkCard : Colors.white;
    final titleColor = isDark ? Colors.white : const Color(0xFF1E1B4B);

    return Dismissible(
      key: Key(task.id),
      background: _swipeBg(Colors.green, Icons.check_rounded, 'Complete', Alignment.centerLeft),
      secondaryBackground: _swipeBg(Colors.red, Icons.delete_rounded, 'Delete', Alignment.centerRight),
      onDismissed: (dir) {
        if (dir == DismissDirection.startToEnd) onToggle(); else onDelete();
      },
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: task.color.withOpacity(isDark ? 0.3 : 0.15),
              width: 1,
            ),
            boxShadow: [
              // Main shadow (3D depth)
              BoxShadow(
                color: task.color.withOpacity(isDark ? 0.18 : 0.12),
                blurRadius: 16,
                offset: const Offset(0, 6),
                spreadRadius: -2,
              ),
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.25 : 0.06),
                blurRadius: 8,
                offset: const Offset(0, 2),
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
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                // Left accent bar
                Positioned(
                  left: 0, top: 0, bottom: 0,
                  child: Container(
                    width: 4,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [task.color, task.color.withOpacity(0.5)],
                        begin: Alignment.topCenter, end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ),
                // Subtle color wash top-right
                Positioned(
                  top: -20, right: -20,
                  child: Container(
                    width: 80, height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: task.color.withOpacity(isDark ? 0.06 : 0.04),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 10, 14),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: onToggle,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          width: 28, height: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: task.isCompleted
                                ? LinearGradient(colors: [task.color, task.color.withOpacity(0.7)],
                                begin: Alignment.topLeft, end: Alignment.bottomRight)
                                : null,
                            border: task.isCompleted ? null : Border.all(
                                color: isDark ? Colors.white24 : Colors.grey[300]!, width: 2),
                            boxShadow: task.isCompleted
                                ? [BoxShadow(color: task.color.withOpacity(0.45), blurRadius: 8, offset: const Offset(0, 3))]
                                : null,
                          ),
                          child: task.isCompleted
                              ? const Icon(Icons.check_rounded, color: Colors.white, size: 15)
                              : null,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(task.title,
                              style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w700,
                                color: task.isCompleted
                                    ? (isDark ? Colors.white24 : Colors.grey[400])
                                    : titleColor,
                                decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                              ),
                            ),
                            if (task.description != null && task.description!.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Text(task.description!,
                                style: TextStyle(fontSize: 12, color: isDark ? Colors.white38 : Colors.grey[500], height: 1.3),
                                maxLines: 1, overflow: TextOverflow.ellipsis,
                              ),
                            ],
                            const SizedBox(height: 8),
                            Wrap(spacing: 6, runSpacing: 4, children: [
                              _tag(Icons.access_time_rounded, task.timeRangeLabel,
                                  isDark ? AppTheme.darkBorder : Colors.grey[100]!,
                                  isDark ? Colors.white54 : Colors.grey[600]!),
                              _tag(Icons.label_rounded, task.categoryLabel,
                                  task.color.withOpacity(isDark ? 0.2 : 0.1), task.color),
                              _priorityBadge(task.priority, isDark),
                            ]),
                          ],
                        ),
                      ),
                      PopupMenuButton<String>(
                        onSelected: (v) { if (v == 'edit') onEdit(); if (v == 'delete') onDelete(); if (v == 'toggle') onToggle(); },
                        color: isDark ? AppTheme.darkCard : Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 6,
                        itemBuilder: (_) => [
                          _menuItem('toggle', task.isCompleted ? Icons.undo_rounded : Icons.check_circle_rounded,
                              task.isCompleted ? 'Mark Incomplete' : 'Mark Complete',
                              isDark ? Colors.white70 : Colors.grey[700]!, isDark),
                          _menuItem('edit', Icons.edit_rounded, 'Edit',
                              isDark ? Colors.white70 : Colors.grey[700]!, isDark),
                          _menuItem('delete', Icons.delete_rounded, 'Delete', Colors.red, isDark),
                        ],
                        child: Icon(Icons.more_vert, color: isDark ? Colors.white24 : Colors.grey[350], size: 20),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  PopupMenuItem<String> _menuItem(String val, IconData icon, String label, Color color, bool isDark) {
    return PopupMenuItem(
      value: val,
      child: Row(children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 10),
        Text(label, style: TextStyle(color: isDark ? Colors.white : null, fontWeight: FontWeight.w600)),
      ]),
    );
  }

  Widget _tag(IconData icon, String label, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg, borderRadius: BorderRadius.circular(8),
        boxShadow: [BoxShadow(color: fg.withOpacity(0.08), blurRadius: 4, offset: const Offset(0, 1))],
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 10, color: fg),
        const SizedBox(width: 3),
        Text(label, style: TextStyle(fontSize: 10, color: fg, fontWeight: FontWeight.w600)),
      ]),
    );
  }

  Widget _priorityBadge(TaskPriority p, bool isDark) {
    final colors = {TaskPriority.low: Colors.green, TaskPriority.medium: Colors.orange, TaskPriority.high: Colors.red};
    final c = colors[p]!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: c.withOpacity(isDark ? 0.2 : 0.1),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [BoxShadow(color: c.withOpacity(0.12), blurRadius: 4, offset: const Offset(0, 1))],
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 5, height: 5, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(p.name, style: TextStyle(fontSize: 10, color: c, fontWeight: FontWeight.w700)),
      ]),
    );
  }

  Widget _swipeBg(Color color, IconData icon, String label, Alignment alignment) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withOpacity(0.8)],
          begin: alignment == Alignment.centerLeft ? Alignment.centerLeft : Alignment.centerRight,
          end: alignment == Alignment.centerLeft ? Alignment.centerRight : Alignment.centerLeft,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Align(
        alignment: alignment,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ]),
        ),
      ),
    );
  }
}

// ─── Task Detail Sheet ────────────────────────────────────────────────────────
class _TaskDetailSheet extends StatelessWidget {
  final Task task;
  const _TaskDetailSheet({required this.task});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF1E1B4B);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Container(
            width: 40, height: 4,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: AppTheme.headerGradient),
              borderRadius: BorderRadius.circular(2),
            ),
          )),
          const SizedBox(height: 20),
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: task.color.withOpacity(isDark ? 0.2 : 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: task.color.withOpacity(0.3), width: 1),
              ),
              child: Text(task.categoryLabel,
                  style: TextStyle(color: task.color, fontWeight: FontWeight.w700, fontSize: 12)),
            ),
            const Spacer(),
            if (task.isCompleted)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.green.withOpacity(0.3), width: 1),
                ),
                child: const Text('✓ Completed',
                    style: TextStyle(color: Colors.green, fontWeight: FontWeight.w700, fontSize: 12)),
              ),
          ]),
          const SizedBox(height: 16),
          Text(task.title,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: textColor)),
          if (task.description != null && task.description!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? AppTheme.darkBorder : const Color(0xFFF5F4FF),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.primaryColor.withOpacity(0.12), width: 1),
              ),
              child: Text(task.description!,
                  style: TextStyle(fontSize: 14, color: isDark ? Colors.white60 : Colors.grey[700], height: 1.5)),
            ),
          ],
          const SizedBox(height: 20),
          Container(
            decoration: BoxDecoration(
              color: isDark ? AppTheme.darkBorder : Colors.grey[50],
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: isDark ? AppTheme.darkSurface : const Color(0xFFEEECFF), width: 1),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.2 : 0.04), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: Column(children: [
              _detailRow(Icons.access_time_rounded, 'Time', task.timeRangeLabel, isDark, AppTheme.primaryColor),
              Divider(height: 1, color: isDark ? AppTheme.darkSurface : const Color(0xFFEEECFF), indent: 56),
              _detailRow(Icons.flag_rounded, 'Priority', task.priorityLabel, isDark, AppTheme.secondaryColor),
              Divider(height: 1, color: isDark ? AppTheme.darkSurface : const Color(0xFFEEECFF), indent: 56),
              _detailRow(Icons.calendar_today_rounded, 'Date',
                  '${task.date.day}/${task.date.month}/${task.date.year}', isDark, AppTheme.mintAccent),
            ]),
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: AppTheme.headerGradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: AppTheme.primaryColor.withOpacity(0.4), blurRadius: 16, offset: const Offset(0, 6)),
                BoxShadow(color: AppTheme.secondaryColor.withOpacity(0.2), blurRadius: 24, offset: const Offset(0, 10)),
              ],
            ),
            child: Material(
              color: Colors.transparent, borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => Navigator.pop(context),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: Text('Close',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15))),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value, bool isDark, Color iconColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(children: [
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [iconColor, iconColor.withOpacity(0.7)],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [BoxShadow(color: iconColor.withOpacity(0.35), blurRadius: 6, offset: const Offset(0, 2))],
          ),
          child: Icon(icon, size: 15, color: Colors.white),
        ),
        const SizedBox(width: 12),
        Text(label,
            style: TextStyle(fontSize: 13, color: isDark ? Colors.white54 : Colors.grey[600], fontWeight: FontWeight.w500)),
        const Spacer(),
        Text(value,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : const Color(0xFF1E1B4B))),
      ]),
    );
  }
}

// ─── Day Filter Sheet ─────────────────────────────────────────────────────────
class _DayFilterSheet extends StatefulWidget {
  final TimeOfDay? startTime, endTime;
  final TaskCategory? category;
  final TaskPriority? priority;
  final Function(TimeOfDay?, TimeOfDay?, TaskCategory?, TaskPriority?) onApply;
  final VoidCallback onClear;

  const _DayFilterSheet({
    required this.startTime, required this.endTime,
    required this.category, required this.priority,
    required this.onApply, required this.onClear,
  });
  @override
  State<_DayFilterSheet> createState() => _DayFilterSheetState();
}

class _DayFilterSheetState extends State<_DayFilterSheet> {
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
    final textColor = isDark ? Colors.white : const Color(0xFF1E1B4B);

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 20, 24, MediaQuery.of(context).viewInsets.bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Container(width: 40, height: 4,
              decoration: BoxDecoration(gradient: const LinearGradient(colors: AppTheme.headerGradient),
                  borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 20),
          Row(children: [
            Text('Filter', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: textColor)),
            const Spacer(),
            TextButton(onPressed: widget.onClear,
                child: const Text('Clear', style: TextStyle(color: AppTheme.accentColor, fontWeight: FontWeight.w700))),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: _timeTile('From', _start, isDark, (t) async {
              final p = await showTimePicker(context: context, initialTime: _start ?? const TimeOfDay(hour: 8, minute: 0));
              if (p != null) setState(() => _start = p);
            })),
            const SizedBox(width: 12),
            Expanded(child: _timeTile('To', _end, isDark, (t) async {
              final p = await showTimePicker(context: context, initialTime: _end ?? const TimeOfDay(hour: 18, minute: 0));
              if (p != null) setState(() => _end = p);
            })),
          ]),
          const SizedBox(height: 14),
          Wrap(spacing: 8, runSpacing: 8,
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
          const SizedBox(height: 12),
          Row(children: TaskPriority.values.map((pri) {
            final sel = _priority == pri;
            final c = {TaskPriority.low: Colors.green, TaskPriority.medium: Colors.orange, TaskPriority.high: Colors.red}[pri]!;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => setState(() => _priority = sel ? null : pri),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
          }).toList()),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: AppTheme.headerGradient),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: AppTheme.primaryColor.withOpacity(0.4), blurRadius: 14, offset: const Offset(0, 5))],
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

  Widget _timeTile(String label, TimeOfDay? time, bool isDark, Function(TimeOfDay?) onPick) {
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
              width: 1.5),
        ),
        child: Row(children: [
          Icon(Icons.access_time_rounded, size: 16,
              color: time != null ? AppTheme.primaryColor : (isDark ? Colors.white38 : Colors.grey[400])),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: TextStyle(fontSize: 10, color: isDark ? Colors.white38 : Colors.grey[500], fontWeight: FontWeight.w600)),
            Text(time?.format(context) ?? 'Any',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                    color: time != null ? AppTheme.primaryColor : (isDark ? Colors.white54 : Colors.grey[600]))),
          ]),
        ]),
      ),
    );
  }
}