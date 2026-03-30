import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

import '../../../core/design/brut_theme.dart';
import '../../providers/note_provider.dart';
import '../../widgets/brut_note_card.dart';

class NotesScreen extends ConsumerWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(noteNotifierProvider);

    return Scaffold(
      backgroundColor: BrutColors.kSweetDaisy,
      appBar: AppBar(
        backgroundColor: BrutColors.kSweetDaisy,
        elevation: 0,
        title: Text('NOTES',
            style: GoogleFonts.archivoBlack(
                color: BrutColors.kBlack, fontSize: 20)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2.5),
          child: Container(color: BrutColors.kBlack, height: 2.5),
        ),
      ),
      body: notes.isEmpty
          ? Center(
              child: Text(
                'YOUR MIND IS EMPTY.\nWRITE SOMETHING.',
                textAlign: TextAlign.center,
                style: GoogleFonts.spaceMono(
                    fontWeight: FontWeight.bold, fontSize: 13),
              ),
            )
          : MasonryGridView.count(
              padding: const EdgeInsets.all(16),
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              itemCount: notes.length,
              itemBuilder: (context, index) {
                final note = notes[index];
                return BrutNoteCard(
                  note: note,
                  onTap: () => context.push('/notes/edit', extra: note),
                ).animate().fadeIn(duration: 300.ms, delay: (index * 50).ms);
              },
            ),
      floatingActionButton: GestureDetector(
        onTap: () => context.push('/notes/add'),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          decoration: BoxDecoration(
            color: BrutColors.kFuzzyPeach,
            border: BrutStyles.brutBorder,
            boxShadow: BrutStyles.brutShadow,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(PhosphorIconsBold.pencilSimple, size: 20),
              const SizedBox(width: 8),
              Text('NEW NOTE', style: GoogleFonts.archivoBlack(fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }
}
