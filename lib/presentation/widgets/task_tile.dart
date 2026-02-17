import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../data/model/task_model.dart';
import '../bloc/tasks_bloc.dart';
import '../screens/task_details_screen.dart';

class TaskTile extends StatelessWidget {
  final TaskModel task;
  const TaskTile({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    // Get the current date, but reset time to 00:00:00
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Get the task date, reset time to 00:00:00 (just to be safe)
    final taskDate = DateTime(task.dueDate.year, task.dueDate.month, task.dueDate.day);

    // Check if taskDate is strictly before today
    final isOverdue = taskDate.isBefore(today) && !task.isCompleted;

    // Determine Status Text & Color
    String statusText;
    Color statusColor;
    Color statusBgColor;

    if (task.isCompleted) {
      statusText = "Done";
      statusColor = Colors.greenAccent;
      statusBgColor = Colors.green.withValues(alpha: 0.15);
    } else if (isOverdue) {
      statusText = "Overdue";
      statusColor = colorScheme.error;
      statusBgColor = colorScheme.error.withValues(alpha: 0.15);
    } else {
      statusText = "Pending";
      statusColor = Colors.orangeAccent;
      statusBgColor = Colors.orange.withValues(alpha: 0.15);
    }

    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) => _confirmDelete(context),
      onDismissed: (_) => context.read<TasksBloc>().add(TaskDeleted(task.id)),
      background: Container(
        decoration: BoxDecoration(
          color: colorScheme.error.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: Icon(Icons.delete_outline_rounded, color: colorScheme.error),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: task.isCompleted
              ? colorScheme.surface.withValues(alpha: 0.5)
              : colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          // Subtle border for uncompleted tasks
          border: task.isCompleted ? null : Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => _showTaskDetailSheet(context),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Custom Checkbox
                  GestureDetector(
                    onTap: () => context.read<TasksBloc>().add(TaskToggledCompleted(task.id)),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: task.isCompleted ? colorScheme.primary : Colors.transparent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: task.isCompleted ? colorScheme.primary : colorScheme.outline,
                          width: 2,
                        ),
                      ),
                      child: task.isCompleted
                          ? const Icon(Icons.check, size: 18, color: Colors.white)
                          : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                            color: task.isCompleted
                                ? colorScheme.onSurface.withValues(alpha: 0.5)
                                : colorScheme.onSurface,
                          ),
                        ),
                        if (task.description.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            task.description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 13, color: colorScheme.onSurfaceVariant),
                          ),
                        ],
                        const SizedBox(height: 10),

                        // Date & Status Row
                        Row(
                          children: [
                            // Date
                            Icon(
                              Icons.calendar_today_rounded,
                              size: 14,
                              color: isOverdue ? colorScheme.error : colorScheme.primary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              DateFormat('MMM d').format(task.dueDate),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: isOverdue ? colorScheme.error : colorScheme.primary,
                              ),
                            ),

                            const SizedBox(width: 12),

                            // Status Badge
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: statusBgColor,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    task.isCompleted
                                        ? Icons.check_circle
                                        : (isOverdue ? Icons.warning : Icons.hourglass_empty),
                                    size: 12,
                                    color: statusColor,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    statusText,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: statusColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<bool> _confirmDelete(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF1E1E1E),
            title: const Text('Delete Task?'),
            content: const Text('This cannot be undone.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Delete', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _showTaskDetailSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TaskDetailSheet(task: task),
    );
  }
}
