library;

typedef TextMatch = ({int start, int end});

const Map<String, String> _bases = {
  'a': 'àáâãäåāăąǎǟǡǻȁȃȧḁạảấầẩẫậắằẳẵặ',
  'b': 'ƀḃḅḇ',
  'c': 'çćĉċčḉ',
  'd': 'ðďđḋḍḏḑḓ',
  'e': 'èéêëēĕėęěȅȇȩḕḗḙḛḝẹẻẽếềểễệ',
  'f': 'ḟ',
  'g': 'ĝğġģǧǵḡ',
  'h': 'ĥħȟḣḥḧḩḫẖ',
  'i': 'ìíîïĩīĭįıǐȉȋḭḯỉị',
  'j': 'ĵǰ',
  'k': 'ķĸǩḱḳḵ',
  'l': 'ĺļľłḷḹḻḽ',
  'm': 'ḿṁṃ',
  'n': 'ñńņňŋǹṅṇṉṋ',
  'o': 'òóôõöøōŏőơǒǫǭǿȍȏȫȭȯȱṍṏṑṓọỏốồổỗộớờởỡợ',
  'p': 'ṕṗ',
  'r': 'ŕŗřȑȓṙṛṝṟ',
  's': 'śŝşšſșṡṣṥṧṩẛ',
  't': 'ţťŧțṫṭṯṱẗ',
  'u': 'ùúûüũūŭůűųưǔǖǘǚǜȕȗṳṵṷṹṻụủứừửữự',
  'v': 'ṽṿ',
  'w': 'ŵẁẃẅẇẉẘ',
  'x': 'ẋẍ',
  'y': 'ýÿŷȳẏẙỳỵỷỹ',
  'z': 'źżžẑẓẕ',
  'α': 'ά',
  'ε': 'έ',
  'η': 'ή',
  'ι': 'ΐίϊ',
  'ο': 'ό',
  'σ': 'ς',
  'υ': 'ΰϋύ',
  'ω': 'ώ',
  'г': 'ѓ',
  'е': 'ѐё',
  'и': 'ѝ',
  'к': 'ќ',
  'у': 'ў',
  'ae': 'æǣǽ',
  'oe': 'œ',
  'ss': 'ß',
  'th': 'þ',
  'ff': 'ﬀ',
  'fi': 'ﬁ',
  'fl': 'ﬂ',
  'ffi': 'ﬃ',
  'ffl': 'ﬄ',
  'st': 'ﬅﬆ',
  "'": '\u2018\u2019\u201A\u02BC',
  '"': '\u201C\u201D\u201E\u00AB\u00BB',
  '-': '\u2010\u2011\u2012\u2013\u2014\u2212',
};

final Map<int, String> _baseOf = {
  for (final e in _bases.entries)
    for (final r in e.value.runes) r: e.key,
};

bool _isMark(int r) =>
    r >= 0x300 && r <= 0x36F ||
    r >= 0x1AB0 && r <= 0x1AFF ||
    r >= 0x1DC0 && r <= 0x1DFF ||
    r >= 0x20D0 && r <= 0x20FF ||
    r >= 0xFE20 && r <= 0xFE2F;

bool _isSpace(int r) =>
    r == 0x20 ||
    r >= 0x09 && r <= 0x0D ||
    r == 0x85 ||
    r == 0xA0 ||
    r >= 0x2000 && r <= 0x200A ||
    r == 0x2028 ||
    r == 0x2029 ||
    r == 0x202F ||
    r == 0x205F ||
    r == 0x3000;

bool _isCut(int r) => r == 0x02 || r == 0xAD || r == 0xFFFE;

bool _isNothing(int r) =>
    r < 0x20 ||
    r >= 0x7F && r < 0xA0 ||
    r == 0xAD ||
    r >= 0x200B && r <= 0x200F ||
    r == 0x2060 ||
    r == 0xFEFF ||
    r == 0xFFFE;

String foldForSearch(String text) => _fold(text, null, null);

String _fold(String text, List<int>? starts, List<int>? ends) {
  final out = StringBuffer();
  var at = 0;
  var length = 0;
  var space = false;
  var cut = false;
  void put(String s, int from, int to) {
    out.write(s);
    length += s.length;
    if (starts == null || ends == null) return;
    for (var i = 0; i < s.length; i++) {
      starts.add(from);
      ends.add(to);
    }
  }

  void stretch(int to) {
    if (ends != null && length > 0) ends[length - 1] = to;
  }

  for (final r in text.runes) {
    final from = at;
    at += r > 0xFFFF ? 2 : 1;
    if (_isSpace(r)) {
      if (cut) continue;
      space ? stretch(at) : put(' ', from, at);
      space = true;
      continue;
    }
    if (_isNothing(r)) {
      cut = cut || !space && _isCut(r);
      continue;
    }
    cut = false;
    if (_isMark(r)) {
      if (!space) stretch(at);
      continue;
    }
    space = false;
    if (r < 0x80) {
      put(String.fromCharCode(r >= 0x41 && r <= 0x5A ? r + 0x20 : r), from, at);
      continue;
    }
    final plain = r >= 0xFF01 && r <= 0xFF5E ? r - 0xFEE0 : r;
    for (final l in String.fromCharCode(plain).toLowerCase().runes) {
      if (!_isMark(l)) put(_baseOf[l] ?? String.fromCharCode(l), from, at);
    }
  }
  return out.toString();
}

String searchQuery(String typed) => foldForSearch(typed).trim();

List<TextMatch> findInText(String text, String query, {int? limit}) {
  if (query.isEmpty || text.isEmpty) return const [];
  final starts = <int>[], ends = <int>[];
  final folded = _fold(text, starts, ends);
  final out = <TextMatch>[];
  var i = folded.indexOf(query);
  while (i >= 0 && (limit == null || out.length < limit)) {
    out.add((start: starts[i], end: ends[i + query.length - 1]));
    i = folded.indexOf(query, i + query.length);
  }
  return out;
}
