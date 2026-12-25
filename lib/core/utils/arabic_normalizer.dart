class ArabicNormalizer {
  static final RegExp _diacritics = RegExp(
    r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640]',
  );
  static final RegExp _punctuation = RegExp(r'[،,.؛:!؟?"\x27()\[\]]');
  static final RegExp _multiSpace = RegExp(r'\s+');

  static String normalize(String input) {
    return input
        .replaceAll(_diacritics, '')
        .replaceAll(_punctuation, ' ')
        .replaceAll(RegExp(r'[أإآٱ]'), 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .replaceAll(_multiSpace, ' ')
        .trim();
  }

  static bool matchesAny(String answer, List<String> accepted) {
    final clean = normalize(answer);
    if (clean.isEmpty) return false;
    return accepted.any((item) => normalize(item) == clean);
  }
}
