import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';

class TaskProvider extends ChangeNotifier {
  final Map<String, List<Task>> _tasksByDate = {};
  bool _isLoaded = false;

  static const String _storageKey = 'tasks_v1';

  TaskProvider() {
    _loadFromPrefs();
  }

  bool get isLoaded => _isLoaded;

  String _dateKey(DateTime date) => '${date.year}-${date.month}-${date.day}';

  // ── Persistence ──────────────────────────────────────────────────────────

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_storageKey);
      if (jsonString != null) {
        final List<dynamic> jsonList = jsonDecode(jsonString) as List<dynamic>;
        for (final item in jsonList) {
          final task = Task.fromJson(item as Map<String, dynamic>);
          _addToMap(task);
        }
      }
    } catch (_) {
      // If loading fails, start fresh
    }
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> _saveToPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final allTasks = <Task>[];
      for (final list in _tasksByDate.values) {
        allTasks.addAll(list);
      }
      final jsonString = jsonEncode(allTasks.map((t) => t.toJson()).toList());
      await prefs.setString(_storageKey, jsonString);
    } catch (_) {
      // Silent fail
    }
  }

  // ── Internal helpers ─────────────────────────────────────────────────────

  void _addToMap(Task task) {
    final key = _dateKey(task.date);
    _tasksByDate.putIfAbsent(key, () => []);
    _tasksByDate[key]!.add(task);
  }

  // ── Public API ────────────────────────────────────────────────────────────

  List<Task> getTasksForDate(DateTime date) {
    return List<Task>.from(_tasksByDate[_dateKey(date)] ?? []);
  }

  List<Task> getTasksForDateFiltered(
      DateTime date, {
        TimeOfDay? startFilter,
        TimeOfDay? endFilter,
        TaskCategory? categoryFilter,
        TaskPriority? priorityFilter,
        bool showCompleted = true,
      }) {
    var tasks = List<Task>.from(_tasksByDate[_dateKey(date)] ?? []);

    if (!showCompleted) tasks = tasks.where((t) => !t.isCompleted).toList();
    if (categoryFilter != null) tasks = tasks.where((t) => t.category == categoryFilter).toList();
    if (priorityFilter != null) tasks = tasks.where((t) => t.priority == priorityFilter).toList();

    if (startFilter != null || endFilter != null) {
      tasks = tasks.where((t) {
        if (t.startTime == null) return true;
        final taskMin = t.startTime!.hour * 60 + t.startTime!.minute;
        if (startFilter != null) {
          if (taskMin < startFilter.hour * 60 + startFilter.minute) return false;
        }
        if (endFilter != null && t.endTime != null) {
          final taskEndMin = t.endTime!.hour * 60 + t.endTime!.minute;
          if (taskEndMin > endFilter.hour * 60 + endFilter.minute) return false;
        }
        return true;
      }).toList();
    }

    tasks.sort((a, b) {
      if (a.startTime == null && b.startTime == null) return 0;
      if (a.startTime == null) return -1;
      if (b.startTime == null) return 1;
      final aMin = a.startTime!.hour * 60 + a.startTime!.minute;
      final bMin = b.startTime!.hour * 60 + b.startTime!.minute;
      return aMin.compareTo(bMin);
    });

    return tasks;
  }

  List<Task> getTasksForWeek(DateTime weekStart) {
    final tasks = <Task>[];
    for (int i = 0; i < 7; i++) {
      tasks.addAll(getTasksForDate(weekStart.add(Duration(days: i))));
    }
    return tasks;
  }

  List<Task> getTasksForMonth(DateTime month) {
    final tasks = <Task>[];
    final first = DateTime(month.year, month.month, 1);
    final last = DateTime(month.year, month.month + 1, 0);
    for (int i = 0; i <= last.day - first.day; i++) {
      tasks.addAll(getTasksForDate(first.add(Duration(days: i))));
    }
    return tasks;
  }

  List<Task> getTasksForYear(int year) {
    final tasks = <Task>[];
    for (int m = 1; m <= 12; m++) {
      tasks.addAll(getTasksForMonth(DateTime(year, m)));
    }
    return tasks;
  }

  bool hasTasksForDate(DateTime date) => getTasksForDate(date).isNotEmpty;

  void addTask(Task task) {
    _addToMap(task);
    notifyListeners();
    _saveToPrefs();
  }

  void updateTask(Task task) {
    final key = _dateKey(task.date);
    final list = _tasksByDate[key];
    if (list != null) {
      final index = list.indexWhere((t) => t.id == task.id);
      if (index != -1) {
        list[index] = task;
        notifyListeners();
        _saveToPrefs();
      }
    }
  }

  void toggleTaskCompletion(Task task) {
    final key = _dateKey(task.date);
    final list = _tasksByDate[key];
    if (list != null) {
      final index = list.indexWhere((t) => t.id == task.id);
      if (index != -1) {
        list[index] = task.copyWith(isCompleted: !task.isCompleted);
        notifyListeners();
        _saveToPrefs();
      }
    }
  }

  void deleteTask(Task task) {
    final key = _dateKey(task.date);
    _tasksByDate[key]?.removeWhere((t) => t.id == task.id);
    notifyListeners();
    _saveToPrefs();
  }
}
