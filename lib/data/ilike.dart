/// Matches [text] against [pattern] the way SQL's `ILIKE '%pattern%'` does.
///
/// Case is ignored, `%` stands for any run of characters and `_` for exactly
/// one. The pattern can sit anywhere in the text, so "vatar" finds "Avatar".
bool ilike(String text, String pattern) {
  final buffer = StringBuffer();
  for (final char in pattern.split('')) {
    if (char == '%') {
      buffer.write('.*');
    } else if (char == '_') {
      buffer.write('.');
    } else {
      buffer.write(RegExp.escape(char));
    }
  }
  return RegExp(
    buffer.toString(),
    caseSensitive: false,
    dotAll: true,
  ).hasMatch(text);
}
