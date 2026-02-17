import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/constant/app_const.dart';
import 'data/model/task_model.dart';
import 'data/repositories/task_repository.dart';
import 'presentation/bloc/tasks_bloc.dart';
import 'presentation/screens/task_list_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(TaskModelAdapter());
  await Hive.openBox<TaskModel>(AppConst.kTasksBoxName);

  final repo = TaskRepository(Hive.box<TaskModel>(AppConst.kTasksBoxName));

  runApp(TaskApp(repository: repo));
}

class TaskApp extends StatelessWidget {
  final TaskRepository repository;
  const TaskApp({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: repository,
      child: BlocProvider(
        create: (context) => TasksBloc(repository: repository)..add(const TasksStarted()),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Task Manager',

          // Force Dark Mode
          themeMode: ThemeMode.dark,

          // Modern Dark Theme
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF0F0F0F),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF6366F1),
              brightness: Brightness.dark,
              surface: const Color(0xFF1E1E1E),
              primary: const Color(0xFF818CF8),
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF0F0F0F),
              elevation: 0,
              centerTitle: false,
            ),
            cardTheme: CardThemeData(
              color: const Color(0xFF1E1E1E),
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              margin: EdgeInsets.zero,
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: const Color(0xFF1E1E1E),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none, // Modern no-border look
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFF6366F1), width: 1.5),
              ),
              contentPadding: const EdgeInsets.all(20),
            ),
            floatingActionButtonTheme: FloatingActionButtonThemeData(
              backgroundColor: const Color(0xFF6366F1),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),

          home: const TasksListScreen(),
        ),
      ),
    );
  }
}
