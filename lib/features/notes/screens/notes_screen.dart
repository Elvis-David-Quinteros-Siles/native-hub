import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/database.dart';
import '../../../core/providers/database_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_body.dart';
import '../notes_filter.dart';
import '../providers/notes_provider.dart';

class NotesScreen extends ConsumerStatefulWidget {
  const NotesScreen({super.key});

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen> {
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final notes = ref.watch(allNotesProvider);
    final hasNotes = notes.value?.isNotEmpty ?? false;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Text('Notas', style: serif(44)),
            ),
            if (hasNotes)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
                child: TextField(
                  textInputAction: TextInputAction.search,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: const InputDecoration(
                    hintText: 'Buscar en tus notas',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
            Expanded(
              child: AsyncBody(
                value: notes,
                builder: (notes) => _NotesList(
                  notes: filterNotes(notes, _query),
                  query: _query,
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/notes/new'),
        icon: const Icon(Icons.add),
        label: const Text('Nueva nota'),
      ),
    );
  }
}

class _NotesList extends StatelessWidget {
  const _NotesList({required this.notes, required this.query});

  final List<Note> notes;
  final String query;

  @override
  Widget build(BuildContext context) {
    if (notes.isEmpty) {
      return MessageBody(
        message: query.trim().isEmpty
            ? 'Todavía no tienes notas.\nEscribe la primera.'
            : 'Ninguna nota contiene «${query.trim()}».',
      );
    }

    return ListView.builder(
      // Deja libre el espacio del botón flotante.
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
      itemCount: notes.length,
      itemBuilder: (_, index) => _NoteItem(
        key: ValueKey(notes[index].id),
        note: notes[index],
        // Solo la primera importante va destacada; si no, todo sería rojo.
        isFeatured: index == 0 && notes.first.isImportant,
      ),
    );
  }
}

class _NoteItem extends ConsumerWidget {
  const _NoteItem({super.key, required this.note, required this.isFeatured});

  final Note note;
  final bool isFeatured;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final dao = ref.read(appDatabaseProvider).notesDao;
    final foreground = isFeatured ? Colors.white : colors.ink;

    return Dismissible(
      key: ValueKey(note.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        child: Icon(Icons.delete_outline, color: colors.accent),
      ),
      onDismissed: (_) {
        dao.deleteNote(note.id);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: const Text('Nota eliminada'),
              persist: false,
              action: SnackBarAction(
                label: 'Deshacer',
                onPressed: () => dao.insertNote(note.toCompanion(true)),
              ),
            ),
          );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: isFeatured ? 10 : 0),
        decoration: isFeatured
            ? const BoxDecoration(
                color: AppColors.red,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(26),
                  topRight: Radius.circular(26),
                  bottomLeft: Radius.circular(26),
                ),
              )
            : BoxDecoration(
                border: Border(bottom: BorderSide(color: colors.line)),
              ),
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => context.push('/notes/${note.id}'),
                child: Padding(
                  padding: isFeatured
                      ? const EdgeInsets.fromLTRB(22, 20, 0, 24)
                      : const EdgeInsets.symmetric(vertical: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isFeatured)
                        const Text(
                          'Importante',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      Text(
                        note.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: serif(isFeatured ? 40 : 28, color: foreground),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        note.body,
                        maxLines: isFeatured ? 3 : 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: isFeatured ? 17 : 15,
                          height: 1.4,
                          color: isFeatured ? Colors.white : colors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: note.isImportant
                  ? 'Quitar importante'
                  : 'Marcar como importante',
              padding: const EdgeInsets.all(12),
              onPressed: () =>
                  dao.updateNote(note.copyWith(isImportant: !note.isImportant)),
              icon: Icon(
                note.isImportant ? Icons.star : Icons.star_border,
                color: isFeatured ? Colors.white : colors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
