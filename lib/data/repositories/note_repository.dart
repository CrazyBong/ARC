import 'package:hive_flutter/hive_flutter.dart';
import '../models/note_model.dart';
import '../local/hive_service.dart';

class NoteRepository {
  final Box<NoteModel> _box = HiveService.notesBox;

  List<NoteModel> getAllNotes() {
    final notes = _box.values.toList();
    notes.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return notes;
  }

  Future<void> addNote(NoteModel note) async {
    await _box.put(note.id, note);
  }

  Future<void> deleteNote(String id) async {
    await _box.delete(id);
  }

  Future<void> updateNote(NoteModel note) async {
    await note.save();
  }
}
