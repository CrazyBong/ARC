import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'screens/shell/app_shell.dart';
import 'screens/home/home_screen.dart';
import 'screens/tasks/tasks_screen.dart';
import 'screens/task_add/add_task_screen.dart';
import 'screens/stats/stats_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/level_up/level_up_screen.dart';
import 'screens/notes/notes_screen.dart';
import 'screens/notes/add_edit_note_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/finance/finance_screen.dart';
import 'screens/finance/add_transaction_screen.dart';
import '../data/models/task_model.dart';
import '../data/models/note_model.dart';
import '../data/repositories/profile_repository.dart';
import '../data/repositories/task_repository.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  redirect: (context, state) {
    final profile = ProfileRepository().getProfile();
    final isOnboarding = state.matchedLocation == '/onboarding';
    if (!profile.onboardingCompleted && !isOnboarding) {
      return '/onboarding';
    }
    return null;
  },
  routes: [
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) {
        final location = state.matchedLocation;
        int index = 0;
        if (location.startsWith('/tasks')) index = 1;
        if (location.startsWith('/notes')) index = 2;
        if (location.startsWith('/finance')) index = 3;
        if (location.startsWith('/stats')) index = 4;
        if (location.startsWith('/profile')) index = 5;
        return AppShell(currentIndex: index, child: child);
      },
      routes: [
        GoRoute(
          path: '/',
          parentNavigatorKey: _shellNavigatorKey,
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/tasks',
          parentNavigatorKey: _shellNavigatorKey,
          builder: (context, state) => const TasksScreen(),
        ),
        GoRoute(
          path: '/notes',
          parentNavigatorKey: _shellNavigatorKey,
          builder: (context, state) => const NotesScreen(),
        ),
        GoRoute(
          path: '/finance',
          parentNavigatorKey: _shellNavigatorKey,
          builder: (context, state) => const FinanceScreen(),
        ),
        GoRoute(
          path: '/stats',
          parentNavigatorKey: _shellNavigatorKey,
          builder: (context, state) => const StatsScreen(),
        ),
        GoRoute(
          path: '/profile',
          parentNavigatorKey: _shellNavigatorKey,
          builder: (context, state) => const ProfileScreen(),
        ),
      ],
    ),

    GoRoute(
      path: '/onboarding',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/tasks/add',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const AddTaskScreen(),
    ),
    GoRoute(
      path: '/tasks/edit',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final task = state.extra as TaskModel?;
        return AddTaskScreen(existingTask: task);
      },
    ),
    GoRoute(
      path: '/notes/add',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const AddEditNoteScreen(),
    ),
    GoRoute(
      path: '/notes/edit',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final note = state.extra as NoteModel?;
        return AddEditNoteScreen(existingNote: note);
      },
    ),
    GoRoute(
      path: '/finance/add',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const AddTransactionScreen(),
    ),
    GoRoute(
      path: '/tasks/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        TaskModel? task = state.extra as TaskModel?;
        if (task == null) {
          final id = state.pathParameters['id'];
          if (id != null) {
            task = TaskRepository().getTask(id);
          }
        }
        if (task == null) return const Scaffold(body: Center(child: Text('Task not found', style: TextStyle(color: Colors.black))));
        return _TaskDetailScreen(task: task);
      },
    ),
    GoRoute(
      path: '/level-up',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final level = state.extra as int? ?? 1;
        return LevelUpScreen(newLevel: level);
      },
    ),
  ],
);

// Inline lightweight task detail screen
class _TaskDetailScreen extends StatelessWidget {
  final TaskModel task;
  const _TaskDetailScreen({required this.task});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF0),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFBF0),
        elevation: 0,
        leading: GestureDetector(
          onTap: () => context.pop(),
          child: const Icon(Icons.arrow_back, color: Color(0xFF1A1A1A)),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2.5),
          child: Container(color: const Color(0xFF1A1A1A), height: 2.5),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: GestureDetector(
                onTap: () => context.push('/tasks/edit', extra: task),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Color(0xFFFEDC7B),
                    border: Border.fromBorderSide(
                        BorderSide(color: Color(0xFF1A1A1A), width: 2.5)),
                  ),
                  child: const Text('EDIT',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF1A1A1A))),
                ),
              ),
            ),
          ),
        ],
        title: const Text('TASK DETAIL'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(task.title,
                style: const TextStyle(
                    fontSize: 28, fontWeight: FontWeight.w900)),
            const SizedBox(height: 16),
            if (task.description != null) ...[
              Text(task.description!,
                  style: const TextStyle(fontSize: 15)),
              const SizedBox(height: 16),
            ],
            Row(
              children: [
                _chip(task.priorityLabel,
                    task.priority == 2
                        ? const Color(0xFFDF6149)
                        : task.priority == 1
                            ? const Color(0xFFFEDC7B)
                            : const Color(0xFFABBA72)),
                const SizedBox(width: 8),
                _chip(task.categoryId.toUpperCase(),
                    const Color(0xFFFFFBF0)),
                const SizedBox(width: 8),
                _chip('+${task.xpReward} XP', const Color(0xFF708240)),
              ],
            ),
            if (task.dueDate != null) ...[
              const SizedBox(height: 16),
              Text(
                'DUE: ${task.dueDate!.day}/${task.dueDate!.month}/${task.dueDate!.year}',
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ],
            const Spacer(),
            if (task.isDone)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Color(0xFFABBA72),
                  border: Border.fromBorderSide(
                      BorderSide(color: Color(0xFF1A1A1A), width: 2.5)),
                ),
                child: const Text('✓ COMPLETED',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        border: const Border.fromBorderSide(
            BorderSide(color: Color(0xFF1A1A1A), width: 2.5)),
        boxShadow: const [
          BoxShadow(color: Color(0xFF1A1A1A), offset: Offset(2, 2))
        ],
      ),
      child: Text(label,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }
}
