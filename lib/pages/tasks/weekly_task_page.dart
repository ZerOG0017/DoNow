import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../models/task.dart';
import '../../repositories/task_repository.dart';
import 'add_task_page.dart';
import 'today_task_page.dart';
import '../home/home_page.dart';
import '../timer/focus_timer_page.dart';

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
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const int _startHour = 8;
  static const int _endHour = 18;
  static const double _hourHeight = 72;
  static const double _timeWidth = 42;

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _weekStart = _getMonday(_selectedDate);

    _loadTasks();
  }

  DateTime _getMonday(DateTime date) {
    return DateTime(date.year, date.month, date.day - date.weekday + 1);
  }

  String _dateKey(DateTime date) {
    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> _loadTasks() async {
    try {
      final tasks = await _repository.getAllTasks();

      if (!mounted) return;

      setState(() {
        _tasks = tasks;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal memuat tugas: $e')));
    }
  }

  Future<void> _openAddTask() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddTaskPage(initialDate: _selectedDate),
      ),
    );

    if (result == true && mounted) {
      await _loadTasks();
    }
  }

  Future<void> _toggleTask(Task task) async {
    if (task.id == null) return;

    try {
      await _repository.updateStatus(
        task.id!,
        task.status == 'completed' ? 'pending' : 'completed',
      );

      if (!mounted) return;
      await _loadTasks();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal memperbarui tugas: $e')));
    }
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
    // Pastikan minggu yang ditampilkan mengikuti tanggal saat ini.
    final currentWeek = _getMonday(DateTime.now());

    if (_weekStart != currentWeek &&
        _dateKey(_weekStart) != _dateKey(currentWeek)) {
      // Tidak mengubah state saat build.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        setState(() {
          _weekStart = currentWeek;
          _selectedDate = DateTime.now();
          _selectedDate = DateTime(
            _selectedDate.year,
            _selectedDate.month,
            _selectedDate.day,
          );
        });
      });
    }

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
                color: const Color(0xFFDBEAFE).withValues(alpha: 0.25),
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
                color: const Color(0xFFE0E7FF).withValues(alpha: 0.3),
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

  Widget _buildWeekHeader(DateTime weekEnd) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: Text(
          '${_months[_weekStart.month - 1]} ${_weekStart.day} - '
          '${_months[weekEnd.month - 1]} ${weekEnd.day}, '
          '${weekEnd.year}',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildWeekCalendar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 14),
      child: Row(
        children: List.generate(7, (index) {
          final date = _weekStart.add(Duration(days: index));
          final selected = _dateKey(date) == _dateKey(_selectedDate);

          final hasTask = _tasks.any((task) => task.taskDate == _dateKey(date));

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
                  color: selected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(13),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.2),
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
                        color: selected ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: hasTask
                            ? (selected ? Colors.white : AppColors.primary)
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

  Widget _buildWeeklyGrid() {
    final weekEnd = _weekStart.add(const Duration(days: 6));

    final weeklyTasks = _tasks.where((task) {
      final date = DateTime.tryParse(task.taskDate);
      if (date == null) return false;

      final day = DateTime(date.year, date.month, date.day);
      return !day.isBefore(_weekStart) && !day.isAfter(weekEnd);
    }).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final dayWidth = (constraints.maxWidth - _timeWidth) / 7;

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: SizedBox(
            height: (_endHour - _startHour) * _hourHeight,
            child: Stack(
              children: [
                for (int hour = _startHour; hour <= _endHour; hour++)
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
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            height: 1,
                            color: AppColors.border.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),

                for (int day = 0; day <= 7; day++)
                  Positioned(
                    top: 0,
                    bottom: 0,
                    left: _timeWidth + day * dayWidth,
                    child: Container(
                      width: 1,
                      color: AppColors.border.withValues(alpha: 0.45),
                    ),
                  ),

                ...weeklyTasks.map((task) {
                  final date = DateTime.tryParse(task.taskDate);
                  if (date == null) return const SizedBox.shrink();

                  final start = task.startTime.split(':');
                  final end = task.endTime.split(':');

                  if (start.length < 2 || end.length < 2) {
                    return const SizedBox.shrink();
                  }

                  final sh = int.tryParse(start[0]);
                  final sm = int.tryParse(start[1]);
                  final eh = int.tryParse(end[0]);
                  final em = int.tryParse(end[1]);

                  if (sh == null || sm == null || eh == null || em == null) {
                    return const SizedBox.shrink();
                  }

                  final startMinutes = sh * 60 + sm;
                  final endMinutes = eh * 60 + em;
                  final gridStart = _startHour * 60;
                  final gridEnd = _endHour * 60;

                  if (startMinutes < gridStart ||
                      startMinutes >= gridEnd ||
                      endMinutes <= startMinutes) {
                    return const SizedBox.shrink();
                  }

                  final visibleEnd = endMinutes.clamp(gridStart, gridEnd);
                  final top = ((startMinutes - gridStart) / 60) * _hourHeight;
                  final height =
                      ((visibleEnd - startMinutes) / 60) * _hourHeight;

                  final completed = task.status == 'completed';

                  return Positioned(
                    top: top,
                    left: _timeWidth + (date.weekday - 1) * dayWidth + 1,
                    width: dayWidth - 2,
                    height: height,
                    child: GestureDetector(
                      onTap: () => _showTaskDetails(task),
                      child: Container(
                        clipBehavior: Clip.hardEdge,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: _categoryColor(task.category),
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: Text(
                            task.title,
                            maxLines: height >= 65 ? 4 : 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              height: 1.25,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              decoration: completed
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                            ),
                          ),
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

  void _showTaskDetails(Task task) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final completed = task.status == 'completed';

        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                task.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 18),
              _detailRow(Icons.category_outlined, 'Kategori', task.category),
              _detailRow(
                Icons.calendar_today_outlined,
                'Tanggal',
                task.taskDate,
              ),
              _detailRow(
                Icons.access_time_rounded,
                'Waktu',
                '${task.startTime} - ${task.endTime}',
              ),
              _detailRow(Icons.flag_outlined, 'Prioritas', task.priority),
              _detailRow(
                Icons.check_circle_outline,
                'Status',
                completed ? 'Selesai' : 'Belum selesai',
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _toggleTask(task);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    completed ? 'Tandai Belum Selesai' : 'Tandai Selesai',
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 12),
          Text(
            '$label: ',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        child: SizedBox(
          height: 74,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(Icons.home_rounded, 'Home', false, () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const HomePage()),
                  (route) => false,
                );
              }),
              _navItem(Icons.assignment_outlined, 'Task', false, () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const TodayTaskPage()),
                );
              }),
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.25),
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
              _navItem(Icons.timer_outlined, 'Timer', false, () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const FocusTimerPage()),
                );
              }),
              _navItem(Icons.person_outline_rounded, 'Profile', false, null),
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
    final color = active ? AppColors.primary : AppColors.textSecondary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
                fontWeight: active ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
