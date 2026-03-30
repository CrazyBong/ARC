import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:path_provider/path_provider.dart';
// import 'package:record/record.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import 'package:video_player/video_player.dart';
import '../../../core/design/brut_theme.dart';
import '../../../data/models/task_model.dart';
import '../../providers/task_provider.dart';
import '../../widgets/brut_audio_widgets.dart';
import '../../widgets/brut_drawing_canvas.dart';
import '../../providers/category_provider.dart';
import '../../../data/models/category_model.dart';

class AddTaskScreen extends ConsumerStatefulWidget {
  final TaskModel? existingTask;
  const AddTaskScreen({super.key, this.existingTask});

  @override
  ConsumerState<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends ConsumerState<AddTaskScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  int _priority = 1; // 0=LOW 1=MED 2=HIGH
  String _category = 'personal';
  DateTime? _dueDate;
  bool _isSaving = false;
  
  // Audio & Media
  // final _audioRecorder = AudioRecorder();
  final dynamic _audioRecorder = null;
  String? _audioPath;
  String? _imagePath;
  String? _videoPath;
  String? _drawingPath;
  VideoPlayerController? _videoController;
  bool _isRecording = false;
  bool _isDrawing = false;
  Stream<double>? _amplitudeStream;

  // Categories are now reactive from the provider

  @override
  void initState() {
    super.initState();
    if (widget.existingTask != null) {
      _titleController.text = widget.existingTask!.title;
      _descController.text = widget.existingTask!.description ?? '';
      _priority = widget.existingTask!.priority;
      _category = widget.existingTask!.categoryId;
      _dueDate = widget.existingTask!.dueDate;
      _audioPath = widget.existingTask!.audioPath;
      _imagePath = widget.existingTask!.imagePath;
      _videoPath = widget.existingTask!.videoPath;
      _drawingPath = widget.existingTask!.drawingPath;
      if (_videoPath != null) _initVideo(_videoPath!);
    }
  }

  void _initVideo(String path) {
    _videoController?.dispose();
    _videoController = VideoPlayerController.file(File(path))
      ..initialize().then((_) {
        if (mounted) {
          setState(() {});
          _videoController!.addListener(() {
            if (mounted && _videoController!.value.isInitialized) {
              final pos = _videoController!.value.position;
              final dur = _videoController!.value.duration;
              if (pos >= dur && dur > Duration.zero) {
                // Update UI when video completes to show play button again
                setState(() {});
              }
            }
          });
        }
      }).catchError((e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to load video')),
          );
        }
      });
  }

  int get _previewXP {
    int base = 10;
    int pBonus = _priority == 2 ? 30 : _priority == 1 ? 15 : 5;
    int dBonus = _dueDate != null ? 10 : 0;
    int descBonus = _descController.text.isNotEmpty ? 5 : 0;
    return base + pBonus + dBonus + descBonus;
  }

  Future<void> _save() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: BrutColors.kCoralBlush,
          content: Text('TASK NEEDS A TITLE, WARRIOR.',
              style: GoogleFonts.spaceMono(fontWeight: FontWeight.bold)),
        ),
      );
      return;
    }
    setState(() => _isSaving = true);
    HapticFeedback.mediumImpact();

    try {
      if (widget.existingTask == null) {
        final task = TaskModel.create(
          title: _titleController.text.trim(),
          description: _descController.text.trim().isEmpty ? null : _descController.text.trim(),
          dueDate: _dueDate,
          priority: _priority,
          categoryId: _category,
          audioPath: _audioPath,
          imagePath: _imagePath,
          videoPath: _videoPath,
          drawingPath: _drawingPath,
        );
        await ref.read(taskNotifierProvider.notifier).addTask(task);
      } else {
        // Create a copy to prevent modifying the state object directly
        final task = widget.existingTask!;
        final updatedTask = TaskModel.create(
          title: _titleController.text.trim(),
          description: _descController.text.trim().isEmpty ? null : _descController.text.trim(),
          dueDate: _dueDate,
          priority: _priority,
          categoryId: _category,
          audioPath: _audioPath,
          imagePath: _imagePath,
          videoPath: _videoPath,
          drawingPath: _drawingPath,
        );
        updatedTask.id = task.id;
        updatedTask.createdAt = task.createdAt;
        updatedTask.status = task.status;
        updatedTask.completedAt = task.completedAt;

        await ref.read(taskNotifierProvider.notifier).updateTask(updatedTask);
      }
      if (mounted) context.pop();
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _startRecording() async {
    if (_audioRecorder == null) return;
    try {
      if (await _audioRecorder.hasPermission()) {
        final dir = await getApplicationDocumentsDirectory();
        final path = '${dir.path}/audio_${DateTime.now().millisecondsSinceEpoch}.m4a';
        // await _audioRecorder.start(const RecordConfig(), path: path);
        debugPrint('Recording to $path'); // Use unused variable
        setState(() {
          _isRecording = true;
          _amplitudeStream = _audioRecorder.onAmplitudeChanged(const Duration(milliseconds: 100)).map((amp) => amp.current);
        });
      }
    } catch (e) {
      debugPrint('Recording error: $e');
    }
  }

  Future<void> _stopRecording() async {
    if (_audioRecorder == null) return;
    final path = await _audioRecorder.stop();
    setState(() {
      _isRecording = false;
      _audioPath = path;
      _amplitudeStream = null;
    });
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _imagePath = picked.path);
    }
  }

  Future<void> _pickAudioFile() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.audio);
    if (result != null && result.files.single.path != null) {
      setState(() => _audioPath = result.files.single.path);
    }
  }

  Future<void> _pickVideo() async {
    final picker = ImagePicker();
    final picked = await picker.pickVideo(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _videoPath = picked.path);
      _initVideo(picked.path);
    }
  }

  Future<void> _saveDrawing(Uint8List? data) async {
    if (data == null) return;
    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/drawing_${DateTime.now().millisecondsSinceEpoch}.png';
    await File(path).writeAsBytes(data);
    setState(() {
      _drawingPath = path;
      _isDrawing = false;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: BrutColors.kBlack,
            onPrimary: BrutColors.kHoneysuckle,
            surface: BrutColors.kSweetDaisy,
            onSurface: BrutColors.kBlack,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  void _showAddCategory() {
    final nameController = TextEditingController();
    int selectedColor = BrutColors.kHoneysuckle.toARGB32();
    
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: BrutColors.kSweetDaisy,
          shape: const RoundedRectangleBorder(side: BorderSide(width: 2.5)),
          title: Text('NEW CATEGORY', style: GoogleFonts.archivoBlack()),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  hintText: 'CATEGORY NAME',
                  hintStyle: GoogleFonts.spaceMono(fontSize: 12),
                  enabledBorder: const OutlineInputBorder(borderSide: BorderSide(width: 2)),
                  focusedBorder: const OutlineInputBorder(borderSide: BorderSide(width: 2.5)),
                ),
              ),
              const SizedBox(height: 20),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    BrutColors.kHoneysuckle,
                    BrutColors.kCoralBlush,
                    BrutColors.kSage,
                    BrutColors.kFuzzyPeach,
                    BrutColors.kMossGreen,
                  ].map((color) {
                    final isSelected = selectedColor == color.toARGB32();
                    return GestureDetector(
                      onTap: () => setDialogState(() => selectedColor = color.toARGB32()),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: color,
                          border: Border.all(width: isSelected ? 3 : 1),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('CANCEL', style: GoogleFonts.archivoBlack(color: BrutColors.kBlack)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: BrutColors.kBlack,
                foregroundColor: BrutColors.kHoneysuckle,
              ),
              onPressed: () {
                if (nameController.text.trim().isNotEmpty) {
                  ref.read(categoryProvider.notifier).addCategory(
                    nameController.text.trim(),
                    selectedColor,
                  );
                  Navigator.pop(ctx);
                }
              },
              child: Text('CREATE', style: GoogleFonts.archivoBlack()),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteCategory(CategoryModel category) {
    // Don't delete "PERSONAL" (default)
    if (category.name == 'PERSONAL') return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: BrutColors.kCoralBlush,
        shape: const RoundedRectangleBorder(side: BorderSide(width: 2.5)),
        title: Text('DELETE CATEGORY?', style: GoogleFonts.archivoBlack()),
        content: Text('REMOVING "${category.name}" FOREVER?', style: GoogleFonts.spaceMono()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('KEEP IT', style: GoogleFonts.archivoBlack(color: BrutColors.kBlack)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: BrutColors.kBlack),
            onPressed: () {
              ref.read(categoryProvider.notifier).deleteCategory(category.id);
              if (_category == category.id) {
                setState(() => _category = 'personal');
              }
              Navigator.pop(ctx);
            },
            child: const Text('DELETE'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _videoController?.dispose();
    _audioRecorder?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scaffold = Scaffold(
      backgroundColor: BrutColors.kSweetDaisy,
      appBar: AppBar(
        backgroundColor: BrutColors.kSweetDaisy,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => context.pop(),
          child: const Icon(PhosphorIconsBold.x, color: BrutColors.kBlack),
        ),
        title: Text(widget.existingTask != null ? 'EDIT TASK' : 'NEW TASK',
            style: GoogleFonts.archivoBlack(
                color: BrutColors.kBlack, fontSize: 20)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: _isSaving ? null : _save,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: BrutColors.kHoneysuckle,
                  border: BrutStyles.brutBorder,
                  boxShadow: BrutStyles.brutShadow,
                ),
                child: Text('SAVE',
                    style: GoogleFonts.archivoBlack(
                        fontSize: 14, color: BrutColors.kBlack)),
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2.5),
          child: Container(color: BrutColors.kBlack, height: 2.5),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title field
            const _SectionLabel('TASK TITLE *'),
            const SizedBox(height: 8),
            _BrutTextField(
              controller: _titleController,
              hint: 'What needs to be crushed?',
              maxLength: 80,
              onChanged: (_) => setState(() {}),
            ),

            const SizedBox(height: 24),

            // Description
            const _SectionLabel('DESCRIPTION'),
            const SizedBox(height: 8),
            _BrutTextField(
              controller: _descController,
              hint: 'Optional details...',
              maxLines: 3,
              maxLength: 500,
              onChanged: (_) => setState(() {}),
            ),

            const SizedBox(height: 24),

            // Priority
            const _SectionLabel('PRIORITY'),
            const SizedBox(height: 8),
            Row(
              children: [
                _PriorityButton(
                    label: 'LOW',
                    color: BrutColors.kSage,
                    selected: _priority == 0,
                    onTap: () => setState(() => _priority = 0)),
                const SizedBox(width: 8),
                _PriorityButton(
                    label: 'MED',
                    color: BrutColors.kHoneysuckle,
                    selected: _priority == 1,
                    onTap: () => setState(() => _priority = 1)),
                const SizedBox(width: 8),
                _PriorityButton(
                    label: 'HIGH',
                    color: BrutColors.kCoralBlush,
                    selected: _priority == 2,
                    onTap: () => setState(() => _priority = 2)),
              ],
            ),

            const SizedBox(height: 24),

            // Category
            const _SectionLabel('CATEGORY'),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ...ref.watch(categoryProvider).map((cat) {
                    final selected = _category == cat.id;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _category = cat.id),
                        onLongPress: () => _showDeleteCategory(cat),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: selected
                                ? BrutColors.kBlack
                                : Color(cat.colorValue),
                            border: BrutStyles.brutBorder,
                            boxShadow: selected ? BrutStyles.brutShadow : [],
                          ),
                          child: Text(
                            cat.name.toUpperCase(),
                            style: GoogleFonts.spaceMono(
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                              color: selected
                                  ? Color(cat.colorValue)
                                  : BrutColors.kBlack,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                  // Add Category Button
                  GestureDetector(
                    onTap: _showAddCategory,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: BrutColors.kSweetDaisy,
                        border: BrutStyles.brutBorder,
                        boxShadow: BrutStyles.brutShadow,
                      ),
                      child: const Icon(PhosphorIconsBold.plus, size: 16),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Due Date
            const _SectionLabel('DUE DATE'),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _pickDate,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _dueDate != null
                      ? BrutColors.kHoneysuckle
                      : BrutColors.kSweetDaisy,
                  border: BrutStyles.brutBorder,
                  boxShadow: BrutStyles.brutShadow,
                ),
                child: Row(
                  children: [
                    const Icon(PhosphorIconsBold.calendarBlank, size: 20),
                    const SizedBox(width: 12),
                    Text(
                      _dueDate != null
                          ? '${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}'
                          : 'PICK A DEADLINE',
                      style: GoogleFonts.spaceMono(
                          fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    const Spacer(),
                    if (_dueDate != null)
                      GestureDetector(
                        onTap: () => setState(() => _dueDate = null),
                        child: const Icon(PhosphorIconsBold.x,
                            size: 16, color: BrutColors.kBlack),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Media Section
            const _SectionLabel('MEDIA & VOICE'),
            const SizedBox(height: 8),
            if (_audioPath != null) ...[
              BrutAudioPlayer(
                source: _audioPath!,
                onDelete: () => setState(() => _audioPath = null),
              ),
              const SizedBox(height: 12),
            ],
            if (_isRecording) ...[
              BrutAudioWaveform(
                amplitudeStream: _amplitudeStream,
                isRecording: _isRecording,
              ),
              const SizedBox(height: 12),
            ],
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onLongPressStart: (_) => _startRecording(),
                    onLongPressEnd: (_) => _stopRecording(),
                    child: _MediaActionButton(
                      icon: _isRecording ? PhosphorIconsFill.microphoneStage : PhosphorIconsBold.microphone,
                      label: _isRecording ? 'RECORDING...' : 'HOLD TO RECORD',
                      color: _isRecording ? BrutColors.kCoralBlush : BrutColors.kHoneysuckle,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('HOLD BUTTON TO RECORD VOICE NOTE'))
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _MediaActionButton(
                    icon: PhosphorIconsBold.image,
                    label: _imagePath != null ? 'IMAGE ATTACHED' : 'ADD IMAGE',
                    color: _imagePath != null ? BrutColors.kSage : BrutColors.kSweetDaisy,
                    onTap: _pickImage,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MediaActionButton(
                    icon: PhosphorIconsBold.videoCamera,
                    label: _videoPath != null ? 'VIDEO ATTACHED' : 'ADD VIDEO',
                    color: _videoPath != null ? BrutColors.kSage : BrutColors.kSweetDaisy,
                    onTap: _pickVideo,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _MediaActionButton(
                    icon: PhosphorIconsBold.paintBrush,
                    label: _drawingPath != null ? 'SKETCH ATTACHED' : 'ADD SKETCH',
                    color: _drawingPath != null ? BrutColors.kSage : BrutColors.kSweetDaisy,
                    onTap: () => setState(() => _isDrawing = true),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MediaActionButton(
                    icon: PhosphorIconsBold.fileAudio,
                    label: 'UPLOAD AUDIO',
                    color: BrutColors.kSweetDaisy,
                    onTap: _pickAudioFile,
                  ),
                ),
              ],
            ),
            if (_imagePath != null) ...[
              const SizedBox(height: 12),
              Stack(
                children: [
                  Container(
                    height: 150,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: BrutStyles.brutBorder,
                      image: DecorationImage(
                        image: FileImage(File(_imagePath!)),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () => setState(() => _imagePath = null),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        color: BrutColors.kCoralBlush,
                        child: const Icon(PhosphorIconsBold.x, size: 16, color: BrutColors.kSweetDaisy),
                      ),
                    ),
                  ),
                ],
              ),
            ],

            if (_videoPath != null && _videoController != null && _videoController!.value.isInitialized) ...[
              const SizedBox(height: 12),
              Stack(
                children: [
                  AspectRatio(
                    aspectRatio: _videoController!.value.aspectRatio,
                    child: Container(
                      decoration: BoxDecoration(border: BrutStyles.brutBorder),
                      child: VideoPlayer(_videoController!),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () => setState(() => _videoPath = null),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        color: BrutColors.kCoralBlush,
                        child: const Icon(PhosphorIconsBold.x, size: 16, color: BrutColors.kSweetDaisy),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: Center(
                      child: IconButton(
                        icon: Icon(
                          _videoController!.value.isPlaying ? PhosphorIconsBold.pause : PhosphorIconsBold.play,
                          color: BrutColors.kSweetDaisy,
                          size: 40,
                        ),
                        onPressed: () {
                          setState(() {
                            _videoController!.value.isPlaying ? _videoController!.pause() : _videoController!.play();
                          });
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ],

            if (_drawingPath != null) ...[
              const SizedBox(height: 12),
              Stack(
                children: [
                   Container(
                    height: 150,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: BrutColors.kSweetDaisy,
                      border: BrutStyles.brutBorder,
                      image: DecorationImage(
                        image: FileImage(File(_drawingPath!)),
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () => setState(() => _drawingPath = null),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        color: BrutColors.kCoralBlush,
                        child: const Icon(PhosphorIconsBold.x, size: 16, color: BrutColors.kSweetDaisy),
                      ),
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 32),

            // XP Preview
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: BrutColors.kMossGreen,
                border: BrutStyles.brutBorder,
                boxShadow: BrutStyles.brutShadow,
              ),
              child: Row(
                children: [
                  const Icon(PhosphorIconsFill.star,
                      color: BrutColors.kSweetDaisy, size: 20),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('XP REWARD',
                          style: GoogleFonts.spaceMono(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: BrutColors.kSweetDaisy)),
                      Text('+$_previewXP XP',
                          style: GoogleFonts.archivoBlack(
                              fontSize: 24, color: BrutColors.kSweetDaisy)),
                    ],
                  ),
                  const Spacer(),
                  Text('COMPLETE THIS\nTO EARN XP',
                      style: GoogleFonts.spaceMono(
                          fontSize: 9,
                          color: BrutColors.kSweetDaisy.withValues(alpha: 0.8))),
                ],
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
    
    return Stack(
      children: [
        scaffold,
        if (_isDrawing)
          Positioned.fill(
            child: Container(
              color: BrutColors.kBlack.withValues(alpha: 0.8),
              padding: const EdgeInsets.all(20),
              child: Center(
                child: BrutDrawingCanvas(
                  onSave: _saveDrawing,
                  onCancel: () => setState(() => _isDrawing = false),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// Sub-widgets ---------------------------------------------------------------

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.spaceMono(
          fontSize: 11, fontWeight: FontWeight.bold, color: BrutColors.kBlack),
    );
  }
}

class _BrutTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final int maxLength;
  final ValueChanged<String>? onChanged;

  const _BrutTextField({
    required this.controller,
    required this.hint,
    this.maxLines = 1,
    this.maxLength = 80,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: BrutColors.kSweetDaisy,
        border: BrutStyles.brutBorder,
        boxShadow: BrutStyles.brutShadow,
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        maxLength: maxLength,
        onChanged: onChanged,
        style: GoogleFonts.spaceMono(fontSize: 14, color: BrutColors.kBlack),
        cursorColor: BrutColors.kBlack,
        cursorWidth: 3,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.spaceMono(
              color: BrutColors.kBlack.withValues(alpha: 0.4), fontSize: 13),
          contentPadding: const EdgeInsets.all(14),
          border: InputBorder.none,
          counterStyle: GoogleFonts.spaceMono(fontSize: 9),
        ),
      ),
    );
  }
}

class _PriorityButton extends StatelessWidget {
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _PriorityButton({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: selected ? color : BrutColors.kSweetDaisy,
            border: Border.all(
              color: selected ? BrutColors.kBlack : BrutColors.kBlack,
              width: selected ? 2.5 : 1.5,
            ),
            boxShadow: selected ? BrutStyles.brutShadow : [],
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.archivoBlack(
              fontSize: 13,
              color: BrutColors.kBlack,
            ),
          ),
        ),
      ),
    );
  }
}

class _MediaActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _MediaActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color,
          border: BrutStyles.brutBorder,
          boxShadow: BrutStyles.brutShadow,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18),
            const SizedBox(width: 8),
            Text(label, style: GoogleFonts.archivoBlack(fontSize: 10)),
          ],
        ),
      ),
    );
  }
}
