import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'dart:convert';
import 'sketch_screen.dart';

import '../../../core/design/brut_theme.dart';
import '../../../data/models/note_model.dart';
import '../../providers/note_provider.dart';
import '../../../core/services/audio_service.dart';

class AddEditNoteScreen extends ConsumerStatefulWidget {
  final NoteModel? existingNote;
  const AddEditNoteScreen({super.key, this.existingNote});

  @override
  ConsumerState<AddEditNoteScreen> createState() => _AddEditNoteScreenState();
}

class _AddEditNoteScreenState extends ConsumerState<AddEditNoteScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  late Color _selectedColor;
  String? _drawingBase64;

  final _colors = [
    BrutColors.kSweetDaisy,
    BrutColors.kFuzzyPeach,
    BrutColors.kSage,
    BrutColors.kMossGreen,
    BrutColors.kHoneysuckle,
    BrutColors.kCoralBlush,
  ];

  @override
  void initState() {
    super.initState();
    if (widget.existingNote != null) {
      _titleController.text = widget.existingNote!.title;
      _contentController.text = widget.existingNote!.content;
      _drawingBase64 = widget.existingNote!.drawingBase64;
      try {
        _selectedColor = Color(
            int.parse(widget.existingNote!.colorHex.replaceAll('#', '0xFF')));
      } catch (_) {
        _selectedColor = BrutColors.kSweetDaisy;
      }
    } else {
      // Pick a random default color
      _colors.shuffle();
      _selectedColor = _colors.first;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (title.isEmpty && content.isEmpty) {
      context.pop();
      return;
    }

    HapticFeedback.mediumImpact();
    await BrutAudioService.playClick();

    String hex =
        '#${_selectedColor.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';

    if (widget.existingNote == null) {
      final note = NoteModel.create(
        title: title,
        content: content,
        colorHex: hex,
      );
      note.drawingBase64 = _drawingBase64;
      ref.read(noteNotifierProvider.notifier).addNote(note);
    } else {
      final note = NoteModel.create(
        title: title,
        content: content,
        colorHex: hex,
      );
      note.id = widget.existingNote!.id;
      note.createdAt = widget.existingNote!.createdAt;
      note.drawingBase64 = _drawingBase64;
      ref.read(noteNotifierProvider.notifier).updateNote(note);
    }
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _selectedColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: GestureDetector(
          onTap: () {
            _save(); // auto save on back
          },
          child: const Icon(PhosphorIconsBold.caretLeft,
              color: BrutColors.kBlack),
        ),
        actions: [
          IconButton(
            icon: const Icon(PhosphorIconsBold.pencil, color: BrutColors.kBlack),
            onPressed: () async {
              final String? result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SketchScreen(
                    initialBase64: _drawingBase64,
                  ),
                ),
              );

              if (result != null) {
                setState(() => _drawingBase64 = result);
              }
            },
          ),
          if (widget.existingNote != null)
            GestureDetector(
              onTap: () async {
                final confirm = await showDialog<bool>(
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
                
                if (confirm == true && mounted) {
                  ref
                      .read(noteNotifierProvider.notifier)
                      .deleteNote(widget.existingNote!.id);
                  context.pop();
                }
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Icon(PhosphorIconsBold.trash, color: BrutColors.kBlack),
              ),
            ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2.5),
          child: Container(color: BrutColors.kBlack, height: 2.5),
        ),
      ),
      body: Column(
        children: [
          // Color picker strip
          Container(
            height: 60,
            decoration: const BoxDecoration(
              color: BrutColors.kBlack,
              border: Border(
                bottom: BorderSide(color: BrutColors.kBlack, width: 2.5),
              ),
            ),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: _colors.length,
              itemBuilder: (context, index) {
                final color = _colors[index];
                final isSelected = color == _selectedColor;
                return GestureDetector(
                  onTap: () {
                    BrutAudioService.playClick();
                    setState(() => _selectedColor = color);
                  },
                  child: Container(
                    width: 36,
                    height: 36,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: color,
                      border: isSelected
                          ? Border.all(color: BrutColors.kSweetDaisy, width: 3)
                          : Border.all(color: BrutColors.kBlack, width: 2),
                    ),
                  ),
                );
              },
            ),
          ),
          
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  TextField(
                    controller: _titleController,
                    style: GoogleFonts.archivoBlack(
                        fontSize: 28, color: BrutColors.kBlack),
                    decoration: InputDecoration(
                      hintText: 'TITLE',
                      hintStyle: GoogleFonts.archivoBlack(
                        fontSize: 28,
                        color: BrutColors.kBlack.withValues(alpha: 0.3),
                      ),
                      border: InputBorder.none,
                    ),
                  ),
                  if (_drawingBase64 != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Stack(
                        children: [
                          Container(
                            width: double.infinity,
                            height: 200,
                            decoration: BoxDecoration(
                              color: BrutColors.kSweetDaisy.withValues(alpha: 0.5),
                              border: BrutStyles.brutBorder,
                              boxShadow: BrutStyles.brutShadow,
                            ),
                            child: Builder(
                              builder: (context) {
                                try {
                                  return Image.memory(
                                    base64Decode(_drawingBase64!),
                                    fit: BoxFit.contain,
                                  );
                                } catch (_) {
                                  return const Center(child: Icon(Icons.broken_image, size: 40));
                                }
                              }
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: GestureDetector(
                              onTap: () => setState(() => _drawingBase64 = null),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: BrutColors.kCoralBlush,
                                  border: Border.fromBorderSide(BorderSide(color: BrutColors.kBlack, width: 2)),
                                ),
                                child: const Icon(PhosphorIconsBold.trash, size: 16, color: BrutColors.kSweetDaisy),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  TextField(
                    controller: _contentController,
                    maxLines: null,
                    style: GoogleFonts.spaceMono(
                        fontSize: 16, color: BrutColors.kBlack),
                    decoration: InputDecoration(
                      hintText: 'Jot something down...',
                      hintStyle: GoogleFonts.spaceMono(
                        fontSize: 16,
                        color: BrutColors.kBlack.withValues(alpha: 0.5),
                      ),
                      border: InputBorder.none,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
