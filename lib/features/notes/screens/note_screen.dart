import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/database.dart';
import '../../../core/providers/database_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_body.dart';
import '../providers/notes_provider.dart';

/// Crea una nota si [noteId] es null; si no, edita la existente.
class NoteScreen extends ConsumerWidget {
  const NoteScreen({super.key, this.noteId});

  final int? noteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = noteId;

    return Scaffold(
      appBar: AppBar(title: Text(id == null ? 'Nueva nota' : 'Editar nota')),
      body: id == null
          ? const _NoteForm(note: null)
          : AsyncBody(
              value: ref.watch(noteByIdProvider(id: id)),
              builder: (note) => _NoteForm(note: note),
            ),
    );
  }
}

class _NoteForm extends ConsumerStatefulWidget {
  const _NoteForm({required this.note});

  final Note? note;

  @override
  ConsumerState<_NoteForm> createState() => _NoteFormState();
}

class _NoteFormState extends ConsumerState<_NoteForm> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.note?.title);
  late final _body = TextEditingController(text: widget.note?.body);
  late bool _isImportant = widget.note?.isImportant ?? false;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      (value ?? '').trim().isEmpty ? 'Este campo es obligatorio' : null;

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final dao = ref.read(appDatabaseProvider).notesDao;
    final title = _title.text.trim();
    final body = _body.text.trim();
    final note = widget.note;

    try {
      if (note == null) {
        await dao.insertNote(
          NotesCompanion.insert(
            title: title,
            body: body,
            isImportant: Value(_isImportant),
          ),
        );
      } else {
        await dao.updateNote(
          note.copyWith(title: title, body: body, isImportant: _isImportant),
        );
      }
      if (mounted) context.pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('No se pudo guardar: $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          TextFormField(
            controller: _title,
            style: serif(28),
            textCapitalization: TextCapitalization.sentences,
            maxLength: 50,
            validator: _required,
            decoration: const InputDecoration(labelText: 'Título'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _body,
            textCapitalization: TextCapitalization.sentences,
            minLines: 8,
            maxLines: null,
            validator: _required,
            decoration: const InputDecoration(
              labelText: 'Contenido',
              alignLabelWithHint: true,
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Importante'),
            subtitle: const Text('Aparece primero en la lista'),
            value: _isImportant,
            onChanged: (value) => setState(() => _isImportant = value),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(widget.note == null ? 'Crear nota' : 'Guardar cambios'),
          ),
        ],
      ),
    );
  }
}
