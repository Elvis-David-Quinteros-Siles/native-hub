import 'package:drift/drift.dart';

import '../database.dart';

part 'notes_dao.g.dart';

@DriftAccessor(tables: [Notes])
class NotesDao extends DatabaseAccessor<AppDatabase> with _$NotesDaoMixin {
  NotesDao(super.attachedDatabase);

  /// Importantes primero y, dentro de cada grupo, las más recientes.
  Stream<List<Note>> watchAllNotes() {
    final query = select(notes)
      ..orderBy([
        (n) => OrderingTerm.desc(n.isImportant),
        (n) => OrderingTerm.desc(n.createdAt),
        (n) => OrderingTerm.desc(n.id),
      ]);

    return query.watch();
  }

  Future<Note> getNoteById(int id) {
    return (select(notes)..where((n) => n.id.equals(id))).getSingle();
  }

  Future<int> insertNote(NotesCompanion note) => into(notes).insert(note);

  Future<bool> updateNote(Note note) => update(notes).replace(note);

  Future<int> deleteNote(int id) {
    return (delete(notes)..where((n) => n.id.equals(id))).go();
  }
}
