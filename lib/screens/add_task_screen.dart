import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../theme/app_theme.dart';

class AddTaskScreen extends StatefulWidget {
  final DateTime initialDate;
  final Task? task;

  const AddTaskScreen({super.key, required this.initialDate, this.task});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  late DateTime _selectedDate;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  Color _selectedColor = const Color(0xFF6C63FF);
  TaskCategory _selectedCategory = TaskCategory.other;
  TaskPriority _selectedPriority = TaskPriority.medium;

  bool get _isEditing => widget.task != null;

  final List<Color> _colorOptions = [
    const Color(0xFF6C63FF),
    const Color(0xFFFF6584),
    const Color(0xFF00E5CC),
    const Color(0xFFFFB347),
    const Color(0xFF4CAF50),
    const Color(0xFF2196F3),
    const Color(0xFF9C27B0),
    const Color(0xFFFF5722),
    const Color(0xFF00BCD4),
    const Color(0xFFE91E63),
    const Color(0xFF795548),
    const Color(0xFF607D8B),
  ];

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();

    _selectedDate = widget.initialDate;
    if (widget.task != null) {
      final t = widget.task!;
      _titleController.text = t.title;
      _descController.text = t.description ?? '';
      _selectedDate = t.date;
      _startTime = t.startTime;
      _endTime = t.endTime;
      _selectedColor = t.color;
      _selectedCategory = t.category;
      _selectedPriority = t.priority;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: Column(
          children: [
            _buildCurvedHeader(isDark),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                  children: [
                    _buildTitleCard(isDark),
                    const SizedBox(height: 16),
                    _buildDateTimeCard(isDark),
                    const SizedBox(height: 16),
                    _buildCategoryCard(isDark),
                    const SizedBox(height: 16),
                    _buildPriorityCard(isDark),
                    const SizedBox(height: 16),
                    _buildColorCard(isDark),
                    const SizedBox(height: 28),
                    _buildSaveButton(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurvedHeader(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _selectedColor,
            _selectedColor.withOpacity(0.75),
            const Color(0xFFFF6584),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(36),
          bottomRight: Radius.circular(36),
        ),
        boxShadow: [
          BoxShadow(
            color: _selectedColor.withOpacity(0.45),
            blurRadius: 30,
            offset: const Offset(0, 14),
            spreadRadius: -4,
          ),
          BoxShadow(
            color: const Color(0xFFFF6584).withOpacity(0.2),
            blurRadius: 44,
            offset: const Offset(0, 22),
            spreadRadius: -8,
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Positioned(
              top: -30, right: -20,
              child: Container(
                width: 140, height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.06),
                ),
              ),
            ),
            Positioned(
              bottom: 0, left: -30,
              child: Container(
                width: 90, height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.06),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 12, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _glassBtn(Icons.arrow_back_ios_new_rounded, () => Navigator.pop(context)),
                      const Spacer(),
                      _glassSaveBtn(),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isEditing ? 'EDIT TASK' : 'NEW TASK',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.75),
                            fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _isEditing ? 'Update your task' : "What's on your mind?",
                          style: const TextStyle(
                            color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                            shadows: [Shadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 2))],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.calendar_today_rounded, color: Colors.white, size: 13),
                              const SizedBox(width: 6),
                              Text(
                                _formatDate(_selectedDate),
                                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _glassBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(8),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
        ),
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }

  Widget _glassSaveBtn() {
    return GestureDetector(
      onTap: _save,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.22),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.4), width: 1),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 3))],
        ),
        child: const Text(
          'Save',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14),
        ),
      ),
    );
  }

  Widget _buildTitleCard(bool isDark) {
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A2E);
    final hintColor = isDark ? Colors.white24 : Colors.grey[300]!;
    return _card3D(
      isDark: isDark, accentColor: _selectedColor,
      child: Column(
        children: [
          Container(
            height: 5,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [_selectedColor, _selectedColor.withOpacity(0.5)]),
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(19), topRight: Radius.circular(19)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _titleController,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: textColor),
                  decoration: InputDecoration(
                    hintText: 'Task title...',
                    hintStyle: TextStyle(color: hintColor, fontWeight: FontWeight.w400),
                    border: InputBorder.none, contentPadding: EdgeInsets.zero, filled: false,
                  ),
                  validator: (v) => v == null || v.isEmpty ? 'Title is required' : null,
                ),
                Divider(color: isDark ? AppTheme.darkBorder : Colors.grey[200]),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _descController,
                  maxLines: 3,
                  style: TextStyle(fontSize: 14, color: isDark ? Colors.white60 : Colors.grey[700]),
                  decoration: InputDecoration(
                    hintText: 'Add description (optional)...',
                    hintStyle: TextStyle(color: isDark ? Colors.white24 : Colors.grey[400]),
                    border: InputBorder.none, contentPadding: EdgeInsets.zero, filled: false,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateTimeCard(bool isDark) {
    return _card3D(
      isDark: isDark, accentColor: AppTheme.primaryColor,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _cardSectionLabel('Date & Time', Icons.event_rounded, isDark),
            const SizedBox(height: 14),
            _fieldTile(
              icon: Icons.calendar_today_rounded,
              label: _formatDate(_selectedDate),
              color: AppTheme.primaryColor,
              isDark: isDark, onTap: _pickDate, isActive: true,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _fieldTile(
                    icon: Icons.access_time_rounded,
                    label: _startTime != null ? _startTime!.format(context) : 'Start time',
                    color: _startTime != null ? AppTheme.primaryColor : (isDark ? Colors.white38 : Colors.grey[400]!),
                    isDark: isDark, onTap: () => _pickTime(true), isActive: _startTime != null,
                  ),
                ),
                if (_startTime != null) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(Icons.arrow_forward_rounded, size: 16, color: isDark ? Colors.white38 : Colors.grey[400]),
                  ),
                  Expanded(
                    child: _fieldTile(
                      icon: Icons.access_time_filled_rounded,
                      label: _endTime != null ? _endTime!.format(context) : 'End time',
                      color: _endTime != null ? AppTheme.mintAccent : (isDark ? Colors.white38 : Colors.grey[400]!),
                      isDark: isDark, onTap: () => _pickTime(false), isActive: _endTime != null,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() { _startTime = null; _endTime = null; }),
                    child: Container(
                      margin: const EdgeInsets.only(left: 6),
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), shape: BoxShape.circle),
                      child: const Icon(Icons.close_rounded, size: 14, color: Colors.red),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryCard(bool isDark) {
    return _card3D(
      isDark: isDark, accentColor: AppTheme.secondaryColor,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _cardSectionLabel('Category', Icons.label_rounded, isDark),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: TaskCategory.values.map((cat) {
                final selected = _selectedCategory == cat;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCategory = cat),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                    decoration: BoxDecoration(
                      gradient: selected ? LinearGradient(colors: [_selectedColor, _selectedColor.withOpacity(0.7)]) : null,
                      color: selected ? null : (isDark ? AppTheme.darkBorder : Colors.grey[100]),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: selected ? _selectedColor : (isDark ? AppTheme.darkBorder : Colors.grey[200]!),
                        width: 1.5,
                      ),
                      boxShadow: selected ? [BoxShadow(color: _selectedColor.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))] : null,
                    ),
                    child: Text(
                      cat.name[0].toUpperCase() + cat.name.substring(1),
                      style: TextStyle(
                        color: selected ? Colors.white : (isDark ? Colors.white60 : Colors.grey[700]),
                        fontWeight: FontWeight.w700, fontSize: 13,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriorityCard(bool isDark) {
    final data = {
      TaskPriority.low: {'color': Colors.green, 'icon': Icons.arrow_downward_rounded, 'label': 'Low'},
      TaskPriority.medium: {'color': Colors.orange, 'icon': Icons.remove_rounded, 'label': 'Medium'},
      TaskPriority.high: {'color': Colors.red, 'icon': Icons.arrow_upward_rounded, 'label': 'High'},
    };
    return _card3D(
      isDark: isDark, accentColor: AppTheme.amberAccent,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _cardSectionLabel('Priority', Icons.flag_rounded, isDark),
            const SizedBox(height: 14),
            Row(
              children: TaskPriority.values.map((pri) {
                final selected = _selectedPriority == pri;
                final d = data[pri]!;
                final c = d['color'] as Color;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedPriority = pri),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: selected ? c : c.withOpacity(isDark ? 0.12 : 0.08),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: selected ? c : c.withOpacity(0.3), width: 1.5),
                        boxShadow: selected ? [BoxShadow(color: c.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 5), spreadRadius: -2)] : null,
                      ),
                      child: Column(
                        children: [
                          Icon(d['icon'] as IconData, color: selected ? Colors.white : c, size: 18),
                          const SizedBox(height: 5),
                          Text(d['label'] as String, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: selected ? Colors.white : c)),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColorCard(bool isDark) {
    return _card3D(
      isDark: isDark, accentColor: _selectedColor,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _cardSectionLabel('Task Color', Icons.palette_rounded, isDark),
            const SizedBox(height: 14),
            Wrap(
              spacing: 12, runSpacing: 12,
              children: _colorOptions.map((color) {
                final selected = _selectedColor.value == color.value;
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = color),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: selected ? 44 : 38, height: selected ? 44 : 38,
                    decoration: BoxDecoration(
                      color: color, shape: BoxShape.circle,
                      border: Border.all(color: selected ? Colors.white : Colors.transparent, width: 2.5),
                      boxShadow: selected
                          ? [BoxShadow(color: color.withOpacity(0.6), blurRadius: 14, offset: const Offset(0, 4))]
                          : [BoxShadow(color: color.withOpacity(0.25), blurRadius: 6, offset: const Offset(0, 2))],
                    ),
                    child: selected ? const Icon(Icons.check_rounded, color: Colors.white, size: 18) : null,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return Container(
      width: double.infinity, height: 56,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_selectedColor, _selectedColor.withOpacity(0.7), const Color(0xFFFF6584)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: _selectedColor.withOpacity(0.5), blurRadius: 20, offset: const Offset(0, 8), spreadRadius: -2),
          BoxShadow(color: const Color(0xFFFF6584).withOpacity(0.3), blurRadius: 30, offset: const Offset(0, 14), spreadRadius: -6),
        ],
      ),
      child: Material(
        color: Colors.transparent, borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18), onTap: _save,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.white, size: 22),
              const SizedBox(width: 10),
              Text(
                _isEditing ? 'Update Task' : 'Add Task',
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 0.3),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card3D({required bool isDark, required Widget child, Color accentColor = AppTheme.primaryColor}) {
    final cardBg = isDark ? AppTheme.darkCard : Colors.white;
    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accentColor.withOpacity(isDark ? 0.18 : 0.1), width: 1),
        boxShadow: [
          BoxShadow(color: accentColor.withOpacity(isDark ? 0.12 : 0.08), blurRadius: 18, offset: const Offset(0, 7), spreadRadius: -2),
          BoxShadow(color: Colors.black.withOpacity(isDark ? 0.22 : 0.05), blurRadius: 8, offset: const Offset(0, 2)),
          BoxShadow(color: Colors.white.withOpacity(isDark ? 0.04 : 0.7), blurRadius: 0, offset: const Offset(0, -1), spreadRadius: 0),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }

  Widget _cardSectionLabel(String label, IconData icon, bool isDark) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: AppTheme.headerGradient),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [BoxShadow(color: AppTheme.primaryColor.withOpacity(0.3), blurRadius: 6, offset: const Offset(0, 2))],
          ),
          child: Icon(icon, color: Colors.white, size: 13),
        ),
        const SizedBox(width: 10),
        Text(
          label.toUpperCase(),
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1, color: isDark ? Colors.white54 : Colors.grey[500]),
        ),
      ],
    );
  }

  Widget _fieldTile({required IconData icon, required String label, required Color color, required bool isDark, required VoidCallback onTap, bool isActive = true}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? color.withOpacity(isDark ? 0.14 : 0.07) : (isDark ? AppTheme.darkBorder : Colors.grey[50]),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isActive ? color.withOpacity(0.5) : (isDark ? AppTheme.darkBorder : Colors.grey[200]!),
            width: 1.5,
          ),
          boxShadow: isActive ? [BoxShadow(color: color.withOpacity(0.15), blurRadius: 8, offset: const Offset(0, 3))] : null,
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 8),
            Expanded(child: Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color), overflow: TextOverflow.ellipsis)),
            Icon(Icons.chevron_right_rounded, size: 16, color: color.withOpacity(0.5)),
          ],
        ),
      ),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<TaskProvider>();
    final task = Task(
      id: widget.task?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      description: _descController.text.trim().isEmpty ? null : _descController.text.trim(),
      date: _selectedDate,
      startTime: _startTime,
      endTime: _endTime,
      color: _selectedColor,
      category: _selectedCategory,
      priority: _selectedPriority,
      isCompleted: widget.task?.isCompleted ?? false,
    );
    if (_isEditing) { provider.updateTask(task); } else { provider.addTask(task); }
    Navigator.pop(context);
  }

  Future<void> _pickDate() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: isDark ? ColorScheme.dark(primary: _selectedColor) : ColorScheme.light(primary: _selectedColor),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? (_startTime ?? const TimeOfDay(hour: 9, minute: 0)) : (_endTime ?? const TimeOfDay(hour: 10, minute: 0)),
    );
    if (picked != null) {
      setState(() { if (isStart) { _startTime = picked; } else { _endTime = picked; } });
    }
  }

  String _formatDate(DateTime date) {
    const months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}
