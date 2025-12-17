import 'package:flutter/material.dart';
import '../models/task.dart';
import '../widgets/priority_badge.dart';
import '../widgets/status_badge.dart';
import '../services/api_service.dart';
import 'task_form_screen.dart';

class TaskDetailScreen extends StatefulWidget {
  final Task task;
  final bool isDarkMode;

  const TaskDetailScreen({
    Key? key,
    required this.task,
    required this.isDarkMode,
  }) : super(key: key);

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  late Task currentTask;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    currentTask = widget.task;
    _loadTaskDetail();
  }

  // Load single task detail from API
  Future<void> _loadTaskDetail() async {
    setState(() {
      isLoading = true;
    });

    try {
      final task = await ApiService.getTask(currentTask.id);
      if (task != null) {
        setState(() {
          currentTask = task;
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading task: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Toggle completion status
  Future<void> _toggleCompletion() async {
    final result = await ApiService.toggleTaskCompletion(currentTask);

    if (result['success'] == true) {
      _loadTaskDetail(); // Reload task detail
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              currentTask.isCompleted
                  ? 'Task marked as pending'
                  : 'Task marked as completed',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${result['message']}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Delete task
  Future<void> _deleteTask() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text('Are you sure you want to delete "${currentTask.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final result = await ApiService.deleteTask(currentTask.id);

      if (result['success'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Task deleted successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true); // Return to previous screen
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${result['message']}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Detail'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadTaskDetail,
            tooltip: 'Refresh',
          ),
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TaskFormScreen(
                    isDarkMode: widget.isDarkMode,
                    task: currentTask,
                  ),
                ),
              );
              if (result == true) {
                _loadTaskDetail(); // Reload after edit
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _deleteTask,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF16213E) : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: (isDark ? Colors.black : Colors.grey)
                              .withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                currentTask.title,
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? Colors.white
                                      : const Color(0xFF2C3E50),
                                ),
                              ),
                            ),
                            StatusBadge(isCompleted: currentTask.isCompleted),
                          ],
                        ),
                        if (currentTask.description != null &&
                            currentTask.description!.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Text(
                            currentTask.description!,
                            style: TextStyle(
                              fontSize: 16,
                              color: isDark
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade700,
                              height: 1.5,
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        const Divider(),
                        const SizedBox(height: 20),
                        _buildDetailRow(
                          Icons.flag,
                          'Priority',
                          PriorityBadge(priority: currentTask.priority),
                        ),
                        const SizedBox(height: 16),
                        if (currentTask.deadline != null)
                          _buildDetailRow(
                            Icons.calendar_today,
                            'Deadline',
                            Text(
                              '${currentTask.deadline!.day}/${currentTask.deadline!.month}/${currentTask.deadline!.year} - ${currentTask.deadline!.hour}:${currentTask.deadline!.minute.toString().padLeft(2, '0')}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                          ),
                        const SizedBox(height: 16),
                        _buildDetailRow(
                          Icons.notifications_active,
                          'Reminder',
                          Text(
                            currentTask.hasReminder ? 'Enabled' : 'Disabled',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: currentTask.hasReminder
                                  ? const Color(0xFF10B981)
                                  : Colors.grey.shade600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Action Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _toggleCompletion,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: currentTask.isCompleted
                            ? Colors.orange
                            : const Color(0xFF10B981),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        currentTask.isCompleted
                            ? 'Mark as Pending'
                            : 'Mark as Completed',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, Widget value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF667EEA).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: const Color(0xFF667EEA),
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey.shade600,
          ),
        ),
        const Spacer(),
        value,
      ],
    );
  }
}