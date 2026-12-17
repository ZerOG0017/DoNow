
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../models/task.dart';
import '../../repositories/task_repository.dart';
import 'add_task_page.dart';
import 'today_task_page.dart';
import '../home/home_page.dart';

class WeeklyTaskPage extends StatefulWidget {
  const WeeklyTaskPage({super.key});

  @override
  State<WeeklyTaskPage> createState() => _WeeklyTaskPageState();
}

class _WeeklyTaskPageState extends State<WeeklyTaskPage> {
  final TaskRepository _repository = TaskRepository();

  List<Task> _tasks = [];
  bool _isLoading = true;

  late DateTime _weekStart;
  late DateTime _selectedDate;

  static const List<String> _days = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'
  ];

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  static const int _startHour = 8;
  static const int _endHour = 18;
  static const double _hourHeight = 58;
  static const double _timeWidth = 43;

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _weekStart = _getMonday(_selectedDate);

    _loadTasks();
  }

  DateTime _getMonday(DateTime date) {
    return DateTime(
      date.year,
      date.month,
      date.day - (date.weekday - 1),
    );
  }

  String _dateKey(DateTime date) {
    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> _loadTasks() async {
    final tasks = await _repository.getAllTasks();

    if (!mounted) return;

    setState(() {
      _tasks = tasks;
      _isLoading = false;
    });
  }

  void _changeWeek(int amount) {
    setState(() {
      _weekStart = _weekStart.add(Duration(days: amount * 7));
      _selectedDate = _weekStart;
    });
  }

  Future<void> _openAddTask() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const AddTaskPage(),
      ),
    );

    if (result == true && mounted) {
      await _loadTasks();
    }
  }

  Future<void> _toggleTask(Task task) async {
    if (task.id == null) return;

    await _repository.updateStatus(
      task.id!,
      task.status == 'completed' ? 'pending' : 'completed',
    );

    if (!mounted) return;
    await _loadTasks();
  }

  Color _categoryColor(String category) {
    final value = category.toLowerCase();

    if (value.contains('kuliah') || value.contains('pcd')) {
      return const Color(0xFFFFE5D9);
    }

    if (value.contains('personal') || value.contains('gym')) {
      return const Color(0xFFDDF5E9);
    }

    if (value.contains('project')) {
      return const Color(0xFFDCEAFF);
    }

    return const Color(0xFFE9EEFF);
  }

  @override
  Widget build(BuildContext context) {
    final weekEnd = _weekStart.add(const Duration(days: 6));

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
            size: 20,
          ),
        ),
        title: const Text(
          'Weekly Task',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ),

      body: Stack(
        children: [
          Positioned(
            top: 150,
            right: -90,
            child: Container(
              width: 230,
              height: 230,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFDBEAFE)
                    .withValues(alpha: 0.25),
              ),
            ),
          ),

          Positioned(
            bottom: 50,
            left: -100,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFE0E7FF)
                    .withValues(alpha: 0.3),
              ),
            ),
          ),

          Column(
            children: [
              _buildWeekHeader(weekEnd),

              _buildWeekCalendar(),

              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      )
                    : _buildWeeklyGrid(),
              ),
            ],
          ),
        ],
      ),

      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  // WEEK RANGE HEADER

  Widget _buildWeekHeader(DateTime weekEnd) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 4,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => _changeWeek(-1),
            icon: const Icon(
              Icons.chevron_left_rounded,
              color: AppColors.textPrimary,
              size: 27,
            ),
          ),

          Expanded(
            child: Center(
              child: Text(
                '${_months[_weekStart.month - 1]} '
                '${_weekStart.day} - '
                '${_months[weekEnd.month - 1]} '
                '${weekEnd.day}, ${weekEnd.year}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),

          IconButton(
            onPressed: () => _changeWeek(1),
            icon: const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textPrimary,
              size: 27,
            ),
          ),
        ],
      ),
    );
  }

  // WEEK CALENDAR

  Widget _buildWeekCalendar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 14),
      child: Row(
        children: List.generate(7, (index) {
          final date = _weekStart.add(Duration(days: index));

          final selected =
              _dateKey(date) == _dateKey(_selectedDate);

          final hasTask = _tasks.any(
            (task) => task.taskDate == _dateKey(date),
          );

          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedDate = date;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.symmetric(horizontal: 2),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.primary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(13),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: AppColors.primary
                                .withValues(alpha: 0.2),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : [],
                ),
                child: Column(
                  children: [
                    Text(
                      _days[index],
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? Colors.white70
                            : AppColors.textSecondary,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      '${date.day}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: selected
                            ? Colors.white
                            : AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: hasTask
                            ? (selected
                                ? Colors.white
                                : AppColors.primary)
                            : Colors.transparent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // WEEKLY TIME GRID

  Widget _buildWeeklyGrid() {
    final weekEnd = _weekStart.add(const Duration(days: 6));

    final weeklyTasks = _tasks.where((task) {
      final date = DateTime.tryParse(task.taskDate);

      if (date == null) return false;

      final day = DateTime(date.year, date.month, date.day);

      return !day.isBefore(_weekStart) &&
          !day.isAfter(weekEnd);
    }).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final dayWidth =
            (constraints.maxWidth - _timeWidth) / 7;

        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: (_endHour - _startHour) * _hourHeight,
            child: Stack(
              children: [
                // HOURLY LINES

                for (int hour = _startHour;
                    hour <= _endHour;
                    hour++)
                  Positioned(
                    top: (hour - _startHour) * _hourHeight,
                    left: 0,
                    right: 0,
                    child: Row(
                      children: [
                        SizedBox(
                          width: _timeWidth,
                          child: Text(
                            '${hour.toString().padLeft(2, '0')}:00',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),

                        Expanded(
                          child: Container(
                            height: 1,
                            color: AppColors.border
                                .withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),

                // DAY SEPARATORS

                for (int day = 0; day <= 7; day++)
                  Positioned(
                    top: 0,
                    bottom: 0,
                    left: _timeWidth + day * dayWidth,
                    child: Container(
                      width: 1,
                      color: AppColors.border
                          .withValues(alpha: 0.45),
                    ),
                  ),

                // TASK CARDS

                ...weeklyTasks.map((task) {
                  final date = DateTime.parse(task.taskDate);
                  final dayIndex = date.weekday - 1;

                  final startParts = task.startTime.split(':');
                  final endParts = task.endTime.split(':');

                  if (startParts.length < 2 ||
                      endParts.length < 2) {
                    return const SizedBox.shrink();
                  }

                  final startHour =
                      int.tryParse(startParts[0]);
                  final startMinute =
                      int.tryParse(startParts[1]);
                  final endHour =
                      int.tryParse(endParts[0]);
                  final endMinute =
                      int.tryParse(endParts[1]);

                  if (startHour == null ||
                      startMinute == null ||
                      endHour == null ||
                      endMinute == null) {
                    return const SizedBox.shrink();
                  }

                  final startMinutes =
                      startHour * 60 + startMinute;

                  final endMinutes =
                      endHour * 60 + endMinute;

                  final gridStart = _startHour * 60;
                  final gridEnd = _endHour * 60;

                  if (startMinutes < gridStart ||
                      startMinutes >= gridEnd ||
                      endMinutes <= startMinutes) {
                    return const SizedBox.shrink();
                  }

                  final visibleEnd =
                      endMinutes.clamp(gridStart, gridEnd);

                  final top =
                      ((startMinutes - gridStart) / 60) *
                          _hourHeight;

                  final height = (((visibleEnd - startMinutes) /
                              60) *
                          _hourHeight)
                      .clamp(28.0, 600.0);

                  return Positioned(
                    top: top,
                    left: _timeWidth + dayIndex * dayWidth + 2,
                    width: dayWidth - 4,
                    height: height,
                    child: GestureDetector(
                      onTap: () => _toggleTask(task),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: _categoryColor(task.category),
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              task.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),

                            const SizedBox(height: 3),

                            Text(
                              task.startTime,
                              style: const TextStyle(
                                fontSize: 8,
                                color: AppColors.textSecondary,
                              ),
                            ),

                            if (task.status == 'completed')
                              const Icon(
                                Icons.check_circle,
                                size: 11,
                                color: AppColors.success,
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  // BOTTOM NAVIGATION

  Widget _buildBottomNavigation() {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.border),
        ),
      ),
      child: SafeArea(
        child: SizedBox(
          height: 74,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(
                Icons.home_rounded,
                'Home',
                false,
                () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const HomePage(),
                    ),
                    (route) => false,
                  );
                },
              ),

              _navItem(
                Icons.assignment_outlined,
                'Task',
                false,
                () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TodayTaskPage(),
                    ),
                  );
                },
              ),

              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary
                          .withValues(alpha: 0.25),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: IconButton(
                  onPressed: _openAddTask,
                  icon: const Icon(
                    Icons.add_rounded,
                    color: Colors.white,
                    size: 29,
                  ),
                ),
              ),

              _navItem(
                Icons.timer_outlined,
                'Timer',
                false,
                null,
              ),

              _navItem(
                Icons.person_outline_rounded,
                'Profile',
                false,
                null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(
    IconData icon,
    String label,
    bool active,
    VoidCallback? onTap,
  ) {
    final color = active
        ? AppColors.primary
        : AppColors.textSecondary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 4,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: color,
                fontWeight: active
                    ? FontWeight.w600
                    : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
