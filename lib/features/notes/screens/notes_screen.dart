import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/database.dart';
import '../../../core/providers/database_provider.dart';
import '../../../core/widgets/async_body.dart';
import '../providers/notes_provider.dart';

class NotesScreen extends ConsumerWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis notas')),
      body: AsyncBody(
        value: ref.watch(allNotesProvider),
        builder: (notes) => _NotesList(notes: notes),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Nueva nota',
        onPressed: () => context.push('/notes/new'),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _NotesList extends ConsumerWidget {
  const _NotesList({required this.notes});

  final List<Note> notes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (notes.isEmpty) {
      return const Center(child: Text('No hay notas. ¡Crea la primera!'));
    }

    return ListView.builder(
      itemCount: notes.length,
      itemBuilder: (context, index) {
        final note = notes[index];

        return Dismissible(
          key: ValueKey(note.id),
          direction: DismissDirection.endToStart,
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 16),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (_) =>
              ref.read(appDatabaseProvider).notesDao.deleteNote(note.id),
          child: ListTile(
            title: Text(note.title),
            subtitle: Text(
              note.body,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            leading: IconButton(
              icon: Icon(
                note.isImportant ? Icons.star : Icons.star_border,
                color: note.isImportant ? Colors.amber : null,
              ),
              onPressed: () => ref
                  .read(appDatabaseProvider)
                  .notesDao
                  .updateNote(note.copyWith(isImportant: !note.isImportant)),
            ),
            onTap: () => context.push('/notes/${note.id}'),
          ),
        );
      },
    );
  }
}
