/// Número con coma decimal, como se escribe en español.
String decimal(double value, int digits) =>
    value.toStringAsFixed(digits).replaceAll('.', ',');

String capitalize(String text) =>
    text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

/// «1 marca», «2 marcas».
String plural(int count, String singular, [String? plural]) =>
    '$count ${count == 1 ? singular : plural ?? '${singular}s'}';
