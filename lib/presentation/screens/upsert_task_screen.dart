import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import 'package:rxdart/rxdart.dart';
import '../../data/model/task_model.dart';

class UpsertTaskScreen extends StatefulWidget {
  final TaskModel? existing;
  const UpsertTaskScreen({super.key, this.existing});

  @override
  State<UpsertTaskScreen> createState() => _UpsertTaskScreenState();
}

class _UpsertTaskScreenState extends State<UpsertTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  late final BehaviorSubject<DateTime> _dueDateSubject;
  late final BehaviorSubject<bool> _completedSubject;

  @override
  void initState() {
    super.initState();
    final exist = widget.existing;
    _titleController.text = exist?.title ?? '';
    _descriptionController.text = exist?.description ?? '';
    _dueDateSubject = BehaviorSubject.seeded(
      exist?.dueDate ?? DateTime.now().add(const Duration(days: 1)),
    );
    _completedSubject = BehaviorSubject.seeded(exist?.isCompleted ?? false);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _dueDateSubject.close();
    _completedSubject.close();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final nowMillis = DateTime.now().millisecondsSinceEpoch;
    final existing = widget.existing;
    final task = TaskModel(
      id: existing?.id ?? const Uuid().v4(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      dueDateMillis: _dueDateSubject.value.millisecondsSinceEpoch,
      isCompleted: _completedSubject.value,
      createdAtMillis: existing?.createdAtMillis ?? nowMillis,
    );
    Navigator.of(context).pop(task);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          isEdit ? 'Edit Task' : 'New Task',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        scrolledUnderElevation: 0,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Title Input
                  TextFormField(
                    controller: _titleController,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                    decoration: const InputDecoration(
                      labelText: 'Task Title',
                      prefixIcon: Icon(Icons.title_rounded),
                    ),
                    validator: (value) => (value == null || value.trim().isEmpty)
                        ? 'Oops you forget to enter title'
                        : null,
                  ),
                  const SizedBox(height: 16),

                  // Description Input
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      alignLabelWithHint: true,
                      prefixIcon: Icon(Icons.notes_rounded),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Date Picker Card
                  StreamBuilder<DateTime>(
                    stream: _dueDateSubject.stream,
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return const SizedBox();
                      final date = snapshot.data!;
                      return InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: date,
                            firstDate: DateTime.now().subtract(const Duration(days: 365)),
                            lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
                            builder: (context, child) => Theme(
                              data: theme.copyWith(
                                colorScheme: theme.colorScheme.copyWith(
                                  surface: const Color(0xFF1E1E1E), 
                                ),
                              ),
                              child: child!,
                            ),
                          );
                          if (picked != null) _dueDateSubject.add(picked);
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: theme.cardTheme.color,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.calendar_month_rounded,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Due Date',
                                    style: TextStyle(
                                      color: theme.colorScheme.onSurfaceVariant,
                                      fontSize: 12,
                                    ),
                                  ),
                                  Text(
                                    DateFormat('MMM dd, yyyy').format(date),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  // Completion Toggle
                  StreamBuilder<bool>(
                    stream: _completedSubject.stream,
                    builder: (context, snapshot) {
                      final isCompleted = snapshot.data ?? false;
                      return Container(
                        decoration: BoxDecoration(
                          color: theme.cardTheme.color,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: SwitchListTile(
                          value: isCompleted,
                          onChanged: (value) => _completedSubject.add(value),
                          title: const Text(
                            'Mark as Completed',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          secondary: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isCompleted
                                  ? Colors.green.withValues(alpha: 0.1)
                                  : Colors.grey.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.check_circle_rounded,
                              color: isCompleted ? Colors.green : Colors.grey,
                            ),
                          ),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 40),

                  // Save Button
                  FilledButton(
                    onPressed: _save,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: Text(
                      isEdit ? 'Save Changes' : 'Create Task',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
}
