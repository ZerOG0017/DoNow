import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../repositories/task_repository.dart';
import '../../models/task.dart';
import 'add_task_page.dart';

class AllTasksPage extends StatefulWidget {
  const AllTasksPage({super.key});

  @override
  State<AllTasksPage> createState() => _AllTasksPageState();
}

class _AllTasksPageState extends State<AllTasksPage> {
  final TaskRepository _repository = TaskRepository();
  List<Task> _tasks = [];
  bool _isLoading = true;
  String _selectedFilter = 'All';

  List<Task> get _filteredTasks {
    if (_selectedFilter == 'Pending') {
      return _tasks.where((task) => task.status != 'completed').toList();
    }

    if (_selectedFilter == 'Completed') {
      return _tasks.where((task) => task.status == 'completed').toList();
    }

    return _tasks;
  }

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final tasks = await _repository.getAllTasks();

    if (!mounted) return;

    setState(() {
      _tasks = tasks;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('All Tasks'),
        backgroundColor: AppColors.surface,
      ),

      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Row(
                    children: ['All', 'Pending', 'Completed'].map((filter) {
                      final isSelected = _selectedFilter == filter;

                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: ChoiceChip(
                            label: Text(filter),
                            selected: isSelected,
                            onSelected: (_) {
                              setState(() {
                                _selectedFilter = filter;
                              });
                            },
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                Expanded(
                  child: _filteredTasks.isEmpty
                      ? const Center(child: Text('Tidak ada tugas.'))
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _filteredTasks.length,

                          itemBuilder: (context, index) {
                            final task = _filteredTasks[index];

                            return Card(
                              color: AppColors.surface,
                              margin: const EdgeInsets.only(bottom: 10),
                              child: ListTile(
                                title: Text(task.title),
                                subtitle: Text(
                                  '${task.taskDate} • ${task.startTime} - ${task.endTime}',
                                ),
                                leading: IconButton(
                                  onPressed: () async {
                                    if (task.id == null) return;

                                    await _repository.updateStatus(
                                      task.id!,
                                      task.status == 'completed'
                                          ? 'pending'
                                          : 'completed',
                                    );

                                    await _loadTasks();
                                  },
                                  icon: Icon(
                                    task.status == 'completed'
                                        ? Icons.check_circle
                                        : Icons.radio_button_unchecked,
                                    color: task.status == 'completed'
                                        ? AppColors.success
                                        : AppColors.primary,
                                  ),
                                ),
                                trailing: PopupMenuButton<String>(
                                  onSelected: (value) async {
                                    if (value == 'edit') {
                                      final result = await Navigator.push<bool>(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              AddTaskPage(task: task),
                                        ),
                                      );

                                      if (result == true && mounted) {
                                        await _loadTasks();
                                      }
                                    } else if (value == 'delete') {
                                      final confirm = await showDialog<bool>(
                                        context: context,
                                        barrierDismissible: false,
                                        builder: (context) => AlertDialog(
                                          title: const Text('Hapus Tugas?'),
                                          content: Text(
                                            'Yakin ingin menghapus "${task.title}"?',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(context, false),
                                              child: const Text('Batal'),
                                            ),
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(context, true),
                                              child: const Text('Hapus'),
                                            ),
                                          ],
                                        ),
                                      );

                                      if (confirm == true && task.id != null) {
                                        await _repository.deleteTask(task.id!);
                                        await _loadTasks();
                                      }
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit'),
                                    ),
                                    const PopupMenuItem(
                                      value: 'delete',
                                      child: Text('Hapus'),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
