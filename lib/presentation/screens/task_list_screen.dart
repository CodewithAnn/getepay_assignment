import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/model/task_model.dart';
import '../bloc/tasks_bloc.dart';
import '../widgets/task_tile.dart';

import 'upsert_task_screen.dart';

class TasksListScreen extends StatelessWidget {
  const TasksListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: CustomScrollView(
            slivers: [
              // Modern Gradient AppBar
              SliverAppBar.large(
                floating: true,
                snap: true,
                pinned: true,
                expandedHeight: 180,
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                surfaceTintColor: Colors.transparent,
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
                  title: const Text(
                    'My Tasks',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      color: Colors.white,
                    ),
                  ),
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          colorScheme.primary.withValues(alpha: 0.15),
                          Theme.of(context).scaffoldBackgroundColor,
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Filter Chips
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: BlocBuilder<TasksBloc, TasksState>(
                    builder: (context, state) {
                      return SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildFilterChip(context, 'All', TasksFilter.all, state),
                            const SizedBox(width: 10),
                            _buildFilterChip(context, 'Pending', TasksFilter.pending, state),
                            const SizedBox(width: 10),
                            _buildFilterChip(context, 'Completed', TasksFilter.completed, state),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Tasks List
              BlocBuilder<TasksBloc, TasksState>(
                builder: (context, state) {
                  if (state.status == TasksStatus.loading) {
                    return const SliverFillRemaining(
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (state.status == TasksStatus.error) {
                    return SliverFillRemaining(
                      child: Center(
                        child: Text(
                          state.errorMessage ?? 'Error',
                          style: TextStyle(color: colorScheme.error),
                        ),
                      ),
                    );
                  }

                  final tasks = state.visibleTasks;

                  if (tasks.isEmpty) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.assignment_add, size: 80, color: colorScheme.surface),
                            const SizedBox(height: 16),
                            Text(
                              'No tasks found',
                              style: TextStyle(
                                color: colorScheme.onSurface.withValues(alpha: 0.5),
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                    sliver: SliverList.separated(
                      itemCount: tasks.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        return TaskTile(task: tasks[index]);
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToAddTask(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Task'),
        elevation: 4,
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context,
    String label,
    TasksFilter filter,
    TasksState state,
  ) {
    final isSelected = state.filter == filter;
    final colorScheme = Theme.of(context).colorScheme;

    // Count logic
    final count = switch (filter) {
      TasksFilter.all => state.allTasks.length,
      TasksFilter.pending => state.allTasks.where((task) => !task.isCompleted).length,
      TasksFilter.completed => state.allTasks.where((task) => task.isCompleted).length,
    };

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      child: FilterChip(
        selected: isSelected,
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white.withValues(alpha: 0.2) : colorScheme.surface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 11,
                  color: isSelected ? Colors.white : colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        onSelected: (_) => context.read<TasksBloc>().add(TasksFilterChanged(filter)),
        backgroundColor: colorScheme.surface,
        selectedColor: colorScheme.primary,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : colorScheme.onSurfaceVariant,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected ? Colors.transparent : colorScheme.outline.withValues(alpha: 0.1),
          ),
        ),
        // border: null,
      ),
    );
  }

  Future<void> _navigateToAddTask(BuildContext context) async {
    final created = await Navigator.of(context).push<TaskModel>(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const UpsertTaskScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.1),
                end: Offset.zero,
              ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
              child: child,
            ),
          );
        },
      ),
    );

    if (created != null && context.mounted) {
      context.read<TasksBloc>().add(TaskAdded(created));
    }
  }
}
