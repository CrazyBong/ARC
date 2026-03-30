import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/design/brut_theme.dart';
import '../../providers/task_provider.dart';
import '../../../core/services/audio_service.dart';
import '../../providers/profile_provider.dart';
import '../../widgets/brut_task_card.dart';

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  String _filter = 'active'; // active | done | overdue | all

  @override
  Widget build(BuildContext context) {
    final allTasks = ref.watch(taskNotifierProvider);

    final displayed = switch (_filter) {
      'done' => allTasks.where((t) => t.isDone).toList(),
      'overdue' => allTasks.where((t) => t.isOverdue).toList(),
      'all' => allTasks,
      _ => allTasks.where((t) => !t.isDone).toList(),
    };

    return Scaffold(
      backgroundColor: BrutColors.kSweetDaisy,
      appBar: AppBar(
        backgroundColor: BrutColors.kSweetDaisy,
        elevation: 0,
        title: Text('ALL TASKS',
            style: GoogleFonts.archivoBlack(
                color: BrutColors.kBlack, fontSize: 20)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2.5),
          child: Container(color: BrutColors.kBlack, height: 2.5),
        ),
      ),
      body: Column(
        children: [
          // Filter row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _FilterChip(
                    label: 'ACTIVE',
                    selected: _filter == 'active',
                    count: allTasks.where((t) => !t.isDone).length,
                    onTap: () => setState(() => _filter = 'active')),
                const SizedBox(width: 8),
                _FilterChip(
                    label: 'OVERDUE',
                    selected: _filter == 'overdue',
                    count: allTasks.where((t) => t.isOverdue).length,
                    color: BrutColors.kCoralBlush,
                    onTap: () => setState(() => _filter = 'overdue')),
                const SizedBox(width: 8),
                _FilterChip(
                    label: 'DONE',
                    selected: _filter == 'done',
                    count: allTasks.where((t) => t.isDone).length,
                    color: BrutColors.kSage,
                    onTap: () => setState(() => _filter = 'done')),
                const SizedBox(width: 8),
                _FilterChip(
                    label: 'ALL',
                    selected: _filter == 'all',
                    count: allTasks.length,
                    onTap: () => setState(() => _filter = 'all')),
              ],
            ),
          ),
          Container(height: 2.5, color: BrutColors.kBlack),

          // Task list
          Expanded(
            child: displayed.isEmpty
                ? Center(
                    child: Text(
                      'NO TASKS HERE.\nYOU\'RE EITHER LEGENDARY\nOR VERY LAZY.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.spaceMono(
                          fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: displayed.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (ctx, i) {
                      final task = displayed[i];
                      return BrutTaskCard(
                        task: task,
                        onComplete: () async {
                          await BrutAudioService.playSuccess();
                          final leveledUp = await ref
                              .read(taskNotifierProvider.notifier)
                              .completeTask(task.id);
                          if (!context.mounted) return;
                          if (leveledUp) {
                            final p = ref.read(profileNotifierProvider);
                            if (!context.mounted) return;
                            context.push('/level-up', extra: p.level);
                          }
                        },
                        onTap: () =>
                            context.push('/tasks/${task.id}', extra: task),
                        onEdit: () =>
                            context.push('/tasks/edit', extra: task),
                        onDelete: () => ref
                            .read(taskNotifierProvider.notifier)
                            .deleteTask(task.id),
                      ).animate().fadeIn(
                            duration: 300.ms,
                            delay: (i * 50).ms,
                          );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: Semantics(
        label: 'Add new task',
        button: true,
        child: GestureDetector(
          onTap: () => context.push('/tasks/add'),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            decoration: BoxDecoration(
              color: BrutColors.kHoneysuckle,
              border: BrutStyles.brutBorder,
              boxShadow: BrutStyles.brutShadow,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(PhosphorIconsBold.plus, size: 20),
                const SizedBox(width: 8),
                Text('NEW TASK', style: GoogleFonts.archivoBlack(fontSize: 14)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final int count;
  final Color? color;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.count,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? (color ?? BrutColors.kBlack)
              : BrutColors.kSweetDaisy,
          border: BrutStyles.brutBorder,
          boxShadow: selected ? BrutStyles.brutShadow : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: GoogleFonts.spaceMono(
                fontWeight: FontWeight.bold,
                fontSize: 11,
                color: selected
                    ? (color != null ? BrutColors.kBlack : BrutColors.kHoneysuckle)
                    : BrutColors.kBlack,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: selected
                    ? BrutColors.kSweetDaisy
                    : BrutColors.kHoneysuckle,
                border: Border.all(color: BrutColors.kBlack, width: 1.5),
              ),
              child: Text(
                '$count',
                style: GoogleFonts.spaceMono(
                    fontWeight: FontWeight.bold, fontSize: 9),
              ),
            )
          ],
        ),
      ),
    );
  }
}
