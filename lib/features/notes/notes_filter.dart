import '../../core/database/database.dart';

const _accents = {'á': 'a', 'é': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u', 'ü': 'u'};

String _normalize(String text) =>
    text.toLowerCase().replaceAllMapped(RegExp('[áéíóúü]'), (match) {
      return _accents[match[0]]!;
    });

/// Notas que contienen [query], sin distinguir mayúsculas ni tildes.
List<Note> filterNotes(List<Note> notes, String query) {
  final text = _normalize(query.trim());
  if (text.isEmpty) return notes;

  return [
    for (final note in notes)
      if (_normalize('${note.title}\n${note.body}').contains(text)) note,
  ];
}
