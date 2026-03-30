import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/note_model.dart';
import '../../data/repositories/note_repository.dart';

final noteRepositoryProvider = Provider<NoteRepository>((_) => NoteRepository());

final noteNotifierProvider = StateNotifierProvider<NoteNotifier, List<NoteModel>>((ref) {
  return NoteNotifier(ref.read(noteRepositoryProvider));
});

class NoteNotifier extends StateNotifier<List<NoteModel>> {
  final NoteRepository _repo;

  NoteNotifier(this._repo) : super([]) {
    _load();
  }

  void _load() {
    state = _repo.getAllNotes();
  }

  void refresh() => _load();

  Future<void> addNote(NoteModel note) async {
    await _repo.addNote(note);
    _load();
  }

  Future<void> updateNote(NoteModel note) async {
    await _repo.updateNote(note);
    _load();
  }

  Future<void> deleteNote(String id) async {
    await _repo.deleteNote(id);
    _load();
  }
}
