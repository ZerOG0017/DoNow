
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../models/task.dart';
import '../../repositories/task_repository.dart';
import 'add_task_page.dart';
import 'today_task_page.dart';
import '../home/home_page.dart';
import '../timer/focus_timer_page.dart';

class OnGoingTaskPage extends StatefulWidget {
  const OnGoingTaskPage({super.key});

  @override
  State<OnGoingTaskPage> createState() => _OnGoingTaskPageState();
}

class _OnGoingTaskPageState extends State<OnGoingTaskPage> {
  final TaskRepository _repository = TaskRepository();

  List<Task> _tasks = [];
  bool _isLoading = true;

  List<Task> get _ongoingTasks =>
      _tasks.where((task) => task.status == 'ongoing').toList();

  List<Task> get _pendingTasks =>
      _tasks.where((task) => task.status == 'pending').toList();

  @override
  void initState() {
    super.initState();
    _loadTasks();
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

      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat tugas: $e')),
      );
    }
  }

  Future<void> _changeStatus(Task task, String status) async {
    if (task.id == null) return;

    try {
      await _repository.updateStatus(task.id!, status);
      await _loadTasks();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            status == 'ongoing'
                ? 'Tugas dimulai!'
                : 'Tugas berhasil diselesaikan!',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memperbarui tugas: $e')),
      );
    }
  }

  Future<void> _editTask(Task task) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddTaskPage(task: task),
      ),
    );

    if (result == true) {
      await _loadTasks();
    }
  }

  Future<void> _openAddTask() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const AddTaskPage(),
      ),
    );

    if (result == true) {
      await _loadTasks();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text(
          'On Going',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadTasks,
              color: AppColors.primary,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  _buildSummary(),
                  const SizedBox(height: 26),

                  _buildSectionTitle(
                    'Currently Working',
                    _ongoingTasks.length,
                  ),
                  const SizedBox(height: 12),

                  if (_ongoingTasks.isEmpty)
                    _buildEmptyState(
                      Icons.play_circle_outline_rounded,
                      'Belum ada tugas yang dikerjakan.',
                    )
                  else
                    ..._ongoingTasks.map(
                      (task) => _buildTaskCard(task, true),
                    ),

                  const SizedBox(height: 28),

                  _buildSectionTitle(
                    'Ready to Start',
                    _pendingTasks.length,
                  ),
                  const SizedBox(height: 12),

                  if (_pendingTasks.isEmpty)
                    _buildEmptyState(
                      Icons.task_alt_rounded,
                      'Tidak ada tugas yang menunggu.',
                    )
                  else
                    ..._pendingTasks.map(
                      (task) => _buildTaskCard(task, false),
                    ),
                ],
              ),
            ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildSummary() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Keep it going!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${_ongoingTasks.length} tugas sedang kamu kerjakan',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.trending_up_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, int count) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 9,
            vertical: 3,
          ),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '$count',
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTaskCard(Task task, bool isOngoing) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  task.title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => _editTask(task),
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 19,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),

          if (task.description.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              task.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],

          const SizedBox(height: 12),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _infoChip(
                Icons.access_time_rounded,
                '${task.startTime} - ${task.endTime}',
              ),
              _infoChip(
                Icons.calendar_today_outlined,
                task.taskDate,
              ),
              _infoChip(
                Icons.category_outlined,
                task.category,
              ),
            ],
          ),

          const SizedBox(height: 15),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                _changeStatus(
                  task,
                  isOngoing ? 'completed' : 'ongoing',
                );
              },
              icon: Icon(
                isOngoing
                    ? Icons.check_circle_outline
                    : Icons.play_arrow_rounded,
                size: 19,
              ),
              label: Text(
                isOngoing ? 'Mark as Completed' : 'Start Task',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: isOngoing
                    ? const Color(0xFF16A34A)
                    : AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 13,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(IconData icon, String message) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 25),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 34,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 9),
          Text(
            message,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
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
                  MaterialPageRoute(
                    builder: (_) => const HomePage(),
                  ),
                  (route) => false,
                );
              }),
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
              _navItem(
                Icons.timer_outlined,
                'Timer',
                false,
                () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const FocusTimerPage(),
                    ),
                  );
                },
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
