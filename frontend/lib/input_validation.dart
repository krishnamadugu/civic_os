part of 'main.dart';

final _labelControls = RegExp(
  r'[<>\x00-\x1f\x7f-\x9f\u061c\u200e\u200f\u2028-\u202e\u2066-\u2069]',
);
final _documentControls = RegExp(
  r'[<>\x00-\x08\x0b\x0c\x0e-\x1f\x7f-\x9f\u061c\u200e\u200f\u2028-\u202e\u2066-\u2069]',
);
final _measurementSyntax = RegExp(
  r'^[+-]?(?:[0-9]+(?:\.[0-9]*)?|\.[0-9]+)(?:[eE][+-]?[0-9]+)?$',
);

String? _labelError(String? value, {int minLength = 1, int maxLength = 60}) {
  final raw = value ?? '';
  if (_labelControls.hasMatch(raw)) {
    return 'Use plain text without angle brackets or control characters';
  }
  if (raw.trim().runes.length < minLength) {
    return minLength == 1
        ? 'Enter a label'
        : 'Enter at least $minLength characters';
  }
  if (raw.runes.length > maxLength) return 'Use $maxLength characters or fewer';
  return null;
}

String _validatedDocumentText(List<int> bytes) {
  final text = utf8.decode(bytes);
  if (_documentControls.hasMatch(text)) {
    throw const FormatException(
      'Use plain text without angle brackets or control characters.',
    );
  }
  if (text.trim().isEmpty) {
    throw const FormatException('Choose a file containing text.');
  }
  return text;
}
