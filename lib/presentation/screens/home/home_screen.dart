import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:marquee/marquee.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../core/design/brut_theme.dart';
import '../../../core/design/components/brut_progress_bar.dart';
import '../../../data/models/task_model.dart';
import '../../providers/task_provider.dart';
import '../../providers/profile_provider.dart';
import '../../widgets/brut_task_card.dart';
import '../../widgets/xp_toast.dart';
import '../../../core/services/audio_service.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String? _xpToastText;

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'RISE AND GRIND,';
    if (hour < 17) return 'KEEP PUSHING,';
    if (hour < 21) return 'EVENING WARRIOR,';
    return 'STILL GRINDING,';
  }

  Future<void> _onCompleteTask(TaskModel task) async {
    final leveledUp =
        await ref.read(taskNotifierProvider.notifier).completeTask(task.id);
    if (!mounted) return;

    setState(() => _xpToastText = '+${task.xpReward} XP');
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _xpToastText = null);

    await BrutAudioService.playSuccess();
    if (leveledUp) {
      final profile = ref.read(profileNotifierProvider);
      if (mounted) {
        context.push('/level-up', extra: profile.level);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(taskNotifierProvider);
    final profile = ref.watch(profileNotifierProvider);
    final today = ref.read(taskNotifierProvider.notifier).todayTasks;
    final overdue = ref.read(taskNotifierProvider.notifier).overdueTasks;

    return Scaffold(
      backgroundColor: BrutColors.kSweetDaisy,
      appBar: AppBar(
        backgroundColor: BrutColors.kSweetDaisy,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(color: BrutColors.kBlack, height: 2.5),
              Container(
                height: 25,
                color: BrutColors.kHoneysuckle,
                child: Marquee(
                  text: '⚡ CRUSH YOUR GOALS // ARC // DO NOT SETTLE // KEEP GRINDING // ',
                  style: GoogleFonts.spaceMono(
                    fontWeight: FontWeight.bold,
                    color: BrutColors.kBlack,
                  ),
                  velocity: 40,
                  blankSpace: 0,
                ),
              ),
              Container(color: BrutColors.kBlack, height: 2.5),
            ],
          ),
        ),
        title: Text(
          'ARC.',
          style: GoogleFonts.archivoBlack(color: BrutColors.kBlack, fontSize: 24),
        ),
        actions: [
          GestureDetector(
            onTap: () => context.go('/profile'),
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: BrutColors.kFuzzyPeach,
                  border: Border.all(color: BrutColors.kBlack, width: 2.5),
                ),
                child: Center(
                  child: Text(
                    profile.displayName.isNotEmpty
                        ? profile.displayName[0].toUpperCase()
                        : 'W',
                    style: GoogleFonts.archivoBlack(
                        fontSize: 16, color: BrutColors.kBlack),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Background Stickers
          const Positioned(
            top: 100,
            right: -20,
            child: _Sticker(icon: PhosphorIconsFill.star, color: BrutColors.kHoneysuckle, angle: 0.3),
          ),
          const Positioned(
            bottom: 150,
            left: -30,
            child: _Sticker(icon: PhosphorIconsFill.lightning, color: BrutColors.kFuzzyPeach, angle: -0.2),
          ),
          const Positioned(
            top: 400,
            right: 40,
            child: _Sticker(icon: PhosphorIconsFill.heart, color: BrutColors.kCoralBlush, angle: 0.1, size: 40),
          ),
          const Positioned(
            bottom: 250,
            right: -10,
            child: _Sticker(icon: PhosphorIconsFill.crown, color: BrutColors.kMossGreen, angle: -0.15),
          ),
          RefreshIndicator(
            onRefresh: () async =>
                ref.read(taskNotifierProvider.notifier).refresh(),
            color: BrutColors.kBlack,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (overdue.isNotEmpty) ...[
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        context.go('/tasks');
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: BrutColors.kCoralBlush,
                          border: BrutStyles.brutBorder,
                          boxShadow: BrutStyles.brutShadow,
                        ),
                        child: Text(
                          '🔴 ${overdue.length} TASK${overdue.length > 1 ? 'S' : ''} OVERDUE · TAP TO HANDLE',
                          style: GoogleFonts.spaceMono(
                              fontWeight: FontWeight.bold,
                              color: BrutColors.kSweetDaisy,
                              fontSize: 12),
                        ),
                      ),
                    ).animate().fadeIn(duration: 300.ms).slideY(begin: -0.3),
                    const SizedBox(height: 16),
                  ],

                  // Greeting
                  Text(
                    _getGreeting(),
                    style: GoogleFonts.spaceMono(
                        color: BrutColors.kBlack,
                        fontSize: 14,
                        fontWeight: FontWeight.bold),
                  ).animate().fadeIn(duration: 400.ms),
                  Text(
                    profile.displayName.toUpperCase(),
                    style: GoogleFonts.archivoBlack(
                        color: BrutColors.kBlack, fontSize: 28),
                  ).animate().fadeIn(duration: 400.ms, delay: 100.ms),
                  const SizedBox(height: 16),

                  // Profile XP Card
                  _ProfileCard(profile: profile)
                      .animate()
                      .fadeIn(duration: 400.ms, delay: 150.ms)
                      .slideY(begin: 0.2),

                  const SizedBox(height: 32),

                  // Today's Tasks
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('TODAY',
                          style: GoogleFonts.archivoBlack(fontSize: 22)),
                      Text(
                        '${today.where((t) => t.isDone).length} / ${today.length} DONE',
                        style: GoogleFonts.spaceMono(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: BrutColors.kMossGreen),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (today.isEmpty)
                    _EmptyState(onAdd: () => context.push('/tasks/add'))
                  else
                    ...today
                        .map(
                          (task) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: BrutTaskCard(
                              task: task,
                              onComplete: () => _onCompleteTask(task),
                              onTap: () =>
                                  context.push('/tasks/${task.id}', extra: task),
                              onDelete: () => ref
                                  .read(taskNotifierProvider.notifier)
                                  .deleteTask(task.id),
                              onEdit: () =>
                                  context.push('/tasks/edit', extra: task),
                            ),
                          ),
                        )
                        .toList()
                        .animate(interval: 50.ms)
                        .fadeIn(duration: 400.ms)
                        .slideX(begin: 0.2, curve: Curves.easeOutQuad),

                  const SizedBox(height: 32),

                  // All active tasks if any
                  if (tasks.where((t) => !t.isDone).length >
                      today.where((t) => !t.isDone).length) ...[
                    Text('UPCOMING',
                        style: GoogleFonts.archivoBlack(fontSize: 22)),
                    const SizedBox(height: 12),
                    ...tasks
                        .where((t) =>
                            !t.isDone &&
                            !today.any((td) => td.id == t.id))
                        .take(5)
                        .map(
                      (task) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: BrutTaskCard(
                          task: task,
                          onComplete: () => _onCompleteTask(task),
                          onTap: () => context.push('/tasks/${task.id}',
                              extra: task),
                          onDelete: () => ref
                              .read(taskNotifierProvider.notifier)
                              .deleteTask(task.id),
                          onEdit: () =>
                              context.push('/tasks/edit', extra: task),
                        ),
                      ),
                        ),
                  ],
                ],
              ),
            ),
          ),
          // XP Toast overlay
          if (_xpToastText != null)
            Positioned(
              top: MediaQuery.of(context).size.height * 0.3,
              left: 0,
              right: 0,
              child: Center(child: XpToast(text: _xpToastText!)),
            ),
        ],
      ),
      floatingActionButton: _AddTaskFab(onTap: () => context.push('/tasks/add')),
    );
  }
}

// Private sub-widgets --------------------------------------------------

class _ProfileCard extends StatelessWidget {
  final dynamic profile;
  const _ProfileCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: BrutColors.kSweetDaisy,
        border: BrutStyles.brutBorder,
        boxShadow: BrutStyles.brutShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('LVL ${profile.level}',
                  style: GoogleFonts.archivoBlack(fontSize: 32)),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: BrutColors.kFuzzyPeach,
                  border: BrutStyles.brutBorder,
                  boxShadow: const [
                    BoxShadow(color: BrutColors.kBlack, offset: Offset(2, 2))
                  ],
                ),
                child: Text(
                  profile.levelTitle,
                  style: GoogleFonts.spaceMono(
                      fontWeight: FontWeight.bold, fontSize: 11),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          BrutProgressBar(
            progress: profile.levelProgress,
            label:
                '${profile.xpInCurrentLevel} / ${profile.xpRequiredForLevel} XP',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(PhosphorIconsFill.fire, color: BrutColors.kMossGreen, size: 18),
              const SizedBox(width: 6),
              Text(
                '${profile.currentStreak} DAY STREAK  ·  ${profile.tasksCompleted} TASKS DONE',
                style: GoogleFonts.spaceMono(
                    fontWeight: FontWeight.bold, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onAdd,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: BrutColors.kHoneysuckle,
          border: BrutStyles.brutBorder,
          boxShadow: BrutStyles.brutShadow,
        ),
        child: Column(
          children: [
            const Icon(PhosphorIconsBold.plus, size: 32),
            const SizedBox(height: 8),
            Text('NO TASKS YET.\nTAP TO ADD YOUR FIRST QUEST.',
                textAlign: TextAlign.center,
                style: GoogleFonts.spaceMono(
                    fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

class _AddTaskFab extends StatelessWidget {
  final VoidCallback onTap;
  const _AddTaskFab({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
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
            Text('NEW TASK',
                style: GoogleFonts.archivoBlack(fontSize: 14)),
          ],
        ),
      ),
    );
  }
}

class _Sticker extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double angle;
  final double size;

  const _Sticker({
    required this.icon,
    required this.color,
    required this.angle,
    this.size = 60,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color,
          border: Border.all(color: BrutColors.kBlack, width: 3),
          boxShadow: const [
            BoxShadow(color: BrutColors.kBlack, offset: Offset(4, 4)),
          ],
        ),
        child: Icon(icon, size: size, color: BrutColors.kBlack),
      ),
    ).animate().fadeIn(duration: 800.ms).scale(begin: const Offset(0.5, 0.5), curve: Curves.elasticOut);
  }
}
