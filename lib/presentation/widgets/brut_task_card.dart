import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/design/brut_theme.dart';
import '../../data/models/task_model.dart';

class BrutTaskCard extends StatefulWidget {
  final TaskModel task;
  final VoidCallback onComplete;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const BrutTaskCard({
    super.key,
    required this.task,
    required this.onComplete,
    required this.onTap,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  State<BrutTaskCard> createState() => _BrutTaskCardState();
}

class _BrutTaskCardState extends State<BrutTaskCard> {
  bool _justCompleted = false;

  @override
  void didUpdateWidget(BrutTaskCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.task.isDone != oldWidget.task.isDone) {
      _justCompleted = false;
    }
  }

  Future<void> _handleComplete() async {
    if (widget.task.isDone) return;
    HapticFeedback.heavyImpact();
    setState(() => _justCompleted = true);
    await Future.delayed(const Duration(milliseconds: 300));
    widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final isDone = task.isDone;
    final isOverdue = task.isOverdue;

    final surfaceColor = isDone
        ? BrutColors.kSage
        : isOverdue
            ? BrutColors.kBlack
            : BrutColors.kSweetDaisy;

    final borderColor =
        isOverdue ? BrutColors.kCoralBlush : BrutColors.kBlack;

    Widget card = Dismissible(
      key: Key(task.id),
      direction: isDone
          ? DismissDirection.endToStart
          : DismissDirection.horizontal,
      confirmDismiss: (dir) async {
        if (dir == DismissDirection.startToEnd && !isDone) {
          await _handleComplete();
          return false; // We handle the state ourselves
        }
        // Swipe left to delete
        final confirm = await showDialog<bool>(
          context: context,
          builder: (_) => _DeleteConfirmDialog(taskTitle: task.title),
        );
        if (confirm == true) widget.onDelete();
        return false;
      },
      background: Container(
        color: BrutColors.kMossGreen,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        child: const Icon(PhosphorIconsBold.check,
            color: BrutColors.kSweetDaisy, size: 28),
      ),
      secondaryBackground: Container(
        color: BrutColors.kCoralBlush,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(PhosphorIconsBold.trash,
            color: BrutColors.kSweetDaisy, size: 28),
      ),
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          widget.onTap();
        },
        child: Container(
          decoration: BoxDecoration(
            color: surfaceColor,
            border: Border.all(color: borderColor, width: BrutStyles.borderWidth),
            boxShadow: isDone ? [] : BrutStyles.brutShadow,
          ),
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Checkbox
              GestureDetector(
                onTap: _handleComplete,
                child: AnimatedContainer(
                  duration: 200.ms,
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isDone || _justCompleted
                        ? BrutColors.kMossGreen
                        : BrutColors.kSweetDaisy,
                    border: BrutStyles.brutBorder,
                  ),
                  child: (isDone || _justCompleted)
                      ? const Icon(PhosphorIconsBold.check,
                          color: BrutColors.kSweetDaisy, size: 18)
                      : null,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: GoogleFonts.spaceMono(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isOverdue
                            ? BrutColors.kCoralBlush
                            : isDone
                                ? BrutColors.kBlack.withValues(alpha: 0.6)
                                : BrutColors.kBlack,
                        decoration:
                            isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    if (task.description != null || task.audioPath != null || task.imagePath != null || task.videoPath != null || task.drawingPath != null) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          if (task.audioPath != null)
                            const _MediaIndicator(icon: PhosphorIconsFill.microphone, color: BrutColors.kHoneysuckle),
                          if (task.imagePath != null) ...[
                            if (task.audioPath != null) const SizedBox(width: 4),
                            const _MediaIndicator(icon: PhosphorIconsFill.image, color: BrutColors.kFuzzyPeach),
                          ],
                          if (task.videoPath != null) ...[
                            if (task.audioPath != null || task.imagePath != null) const SizedBox(width: 4),
                            const _MediaIndicator(icon: PhosphorIconsFill.videoCamera, color: BrutColors.kHoneysuckle),
                          ],
                          if (task.drawingPath != null) ...[
                            if (task.audioPath != null || task.imagePath != null || task.videoPath != null) const SizedBox(width: 4),
                            const _MediaIndicator(icon: PhosphorIconsFill.paintBrush, color: BrutColors.kSage),
                          ],
                          if (task.description != null) ...[
                            if (task.audioPath != null || task.imagePath != null || task.videoPath != null || task.drawingPath != null) const SizedBox(width: 4),
                            const _MediaIndicator(icon: PhosphorIconsFill.textAlignLeft, color: BrutColors.kSweetDaisy),
                          ],
                        ],
                      ),
                    ],
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _Badge(
                          text: task.priorityLabel,
                          color: task.priority == 2
                              ? BrutColors.kCoralBlush
                              : task.priority == 1
                                  ? BrutColors.kHoneysuckle
                                  : BrutColors.kSage,
                        ),
                        _Badge(
                          text: task.categoryId.toUpperCase(),
                          color: BrutColors.kSweetDaisy,
                        ),
                        if (isDone)
                          _Badge(
                            text: 'DONE // +${task.xpReward} XP',
                            color: BrutColors.kMossGreen,
                          ),
                        if (isOverdue)
                          const _Badge(
                            text: 'OVERDUE',
                            color: BrutColors.kCoralBlush,
                          ),
                        if (task.dueDate != null && !isDone)
                          _Badge(
                            text: _formatDate(task.dueDate!),
                            color: BrutColors.kSweetDaisy,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(PhosphorIconsBold.caretRight,
                  size: 16,
                  color: isOverdue
                      ? BrutColors.kCoralBlush
                      : BrutColors.kBlack.withValues(alpha: 0.4)),
              const SizedBox(width: 12),
              Semantics(
                label: 'Edit task',
                button: true,
                child: GestureDetector(
                  onTap: widget.onEdit,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: BrutColors.kBlack,
                      border: Border.all(color: BrutColors.kBlack),
                    ),
                    child: const Icon(PhosphorIconsBold.pencil,
                        size: 14, color: BrutColors.kHoneysuckle),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (isOverdue) {
      return Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          border: Border.all(
              color: BrutColors.kCoralBlush, width: BrutStyles.borderWidth),
        ),
        child: card,
      );
    }
    return card;
  }

  String _formatDate(DateTime d) {
    final months = [
      'JAN','FEB','MAR','APR','MAY','JUN',
      'JUL','AUG','SEP','OCT','NOV','DEC'
    ];
    return '${d.day} ${months[d.month - 1]}';
  }
}

class _Badge extends StatelessWidget {
  final String text;
  final Color color;
  const _Badge({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        border: BrutStyles.brutBorder,
        boxShadow: const [
          BoxShadow(color: BrutColors.kBlack, offset: Offset(1, 1))
        ],
      ),
      child: Text(
        text,
        style: GoogleFonts.spaceMono(
            fontSize: 9, fontWeight: FontWeight.bold, color: BrutColors.kBlack),
      ),
    );
  }
}

class _DeleteConfirmDialog extends StatelessWidget {
  final String taskTitle;
  const _DeleteConfirmDialog({required this.taskTitle});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: BrutColors.kSweetDaisy,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          border: BrutStyles.brutBorder,
          boxShadow: BrutStyles.brutShadow,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('DELETE TASK?', style: GoogleFonts.archivoBlack(fontSize: 18)),
            const SizedBox(height: 8),
            Text('"$taskTitle"',
                style: GoogleFonts.spaceMono(fontSize: 13)),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context, false),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        border: BrutStyles.brutBorder,
                        color: BrutColors.kSweetDaisy,
                      ),
                      child: Text('CANCEL',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.archivoBlack(fontSize: 13)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context, true),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: BrutColors.kCoralBlush, width: 2.5),
                        color: BrutColors.kCoralBlush,
                        boxShadow: BrutStyles.brutShadow,
                      ),
                      child: Text('DELETE',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.archivoBlack(
                              fontSize: 13,
                              color: BrutColors.kSweetDaisy)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MediaIndicator extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _MediaIndicator({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: BrutColors.kBlack, width: 1),
      ),
      child: Icon(icon, size: 10, color: BrutColors.kBlack),
    );
  }
}
