import 'dart:convert';

/// Preserve the existing readable column for ordinary tag names. A comma
/// inside a single name needs its own encoding within the outer CSV field.
const _prefix = 'beecount-tags:v1:';

String encodeCsvTags(Iterable<String> names) {
  final values = names.toList();
  if (values.any((name) => name.contains(',') || name.startsWith(_prefix))) {
    return '$_prefix${jsonEncode(values)}';
  }
  return values.join(',');
}

List<String> decodeCsvTags(String value) {
  final text = value.trim();
  if (text.startsWith('$_prefix[')) {
    final names = jsonDecode(text.substring(_prefix.length));
    if (names is! List || names.any((n) => n is! String || n.trim().isEmpty)) {
      throw const FormatException('Invalid tag list');
    }
    return names.cast<String>().toSet().toList();
  }
  return text
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toSet()
      .toList();
}
