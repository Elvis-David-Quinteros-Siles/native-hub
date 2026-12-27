import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/database/database.dart';
import '../../../core/providers/database_provider.dart';

part 'notes_provider.g.dart';

@riverpod
Stream<List<Note>> allNotes(Ref ref) {
  return ref.watch(appDatabaseProvider).notesDao.watchAllNotes();
}

@riverpod
Future<Note> noteById(Ref ref, {required int id}) {
  return ref.watch(appDatabaseProvider).notesDao.getNoteById(id);
}
