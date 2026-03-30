import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:convert';

import '../../../core/design/brut_theme.dart';
import '../../../data/models/note_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/note_provider.dart';

class BrutNoteCard extends ConsumerWidget {
  final NoteModel note;
  final VoidCallback onTap;

  const BrutNoteCard({
    super.key,
    required this.note,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Determine the color from the hex string
    Color bg = BrutColors.kSweetDaisy;
    try {
      if (note.colorHex.isNotEmpty) {
        bg = Color(int.parse(note.colorHex.replaceAll('#', '0xFF')));
      }
    } catch (_) {}

    return Dismissible(
      key: Key(note.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: BrutColors.kCoralBlush,
            shape: const RoundedRectangleBorder(side: BorderSide(width: 2.5)),
            title: Text('DELETE NOTE?', style: GoogleFonts.archivoBlack()),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text('KEEP', style: GoogleFonts.archivoBlack(color: BrutColors.kBlack)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: BrutColors.kBlack),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('DELETE'),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) {
        ref.read(noteNotifierProvider.notifier).deleteNote(note.id);
      },
      background: Container(
        color: BrutColors.kCoralBlush,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: BrutColors.kSweetDaisy),
      ),
      child: Semantics(
        label: 'Tap to view or edit note',
        button: true,
        child: GestureDetector(
          onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: bg,
            border: BrutStyles.brutBorder,
            boxShadow: BrutStyles.brutShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (note.title.isNotEmpty) ...[
                Text(
                  note.title,
                  style: GoogleFonts.archivoBlack(
                    fontSize: 16,
                    color: BrutColors.kBlack,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
              ],
              if (note.drawingBase64 != null) ...[
                Builder(
                  builder: (context) {
                    try {
                      final bytes = base64Decode(note.drawingBase64!);
                      return ClipRRect(
                        child: Image.memory(
                          bytes,
                          height: 80,
                          width: double.infinity,
                          fit: BoxFit.contain,
                        ),
                      );
                    } catch (e) {
                      return const Center(child: Icon(Icons.broken_image, size: 40, color: BrutColors.kBlack));
                    }
                  },
                ),
                const SizedBox(height: 8),
              ],
              if (note.content.isNotEmpty)
                Text(
                  note.content,
                  style: GoogleFonts.spaceMono(
                    fontSize: 12,
                    color: BrutColors.kBlack.withValues(alpha: 0.8),
                  ),
                  maxLines: 8,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
