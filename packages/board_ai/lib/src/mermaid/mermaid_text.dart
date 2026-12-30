library;

import '../ai_diagram.dart';
import '../ai_layout.dart';
import 'mermaid_error.dart';

typedef MermaidLine = ({int line, String text});

base class MermaidNotes {
  final List<MermaidLine> notDrawn = [];

  List<MermaidLine> get leftOut {
    final order = [...notDrawn.indexed]
      ..sort((a, b) {
        final by = a.$2.line.compareTo(b.$2.line);
        return by != 0 ? by : a.$1.compareTo(b.$1);
      });
    return [for (final (_, line) in order) line];
  }

  void leaveOut(int line, String text) =>
      notDrawn.add((line: line, text: shortPart(text, 60)));

  MermaidError nothingRead() => switch (leftOut.firstOrNull) {
    null => const MermaidError(0, MermaidProblem.noNodes),
    final first => MermaidError(
      first.line,
      MermaidProblem.syntax,
      shortPart(first.text),
    ),
  };

  String label(String raw, int line, {bool code = false, bool breaks = false}) {
    final whole = mermaidLabel(raw, code: code, breaks: breaks);
    if (whole.length <= AiDiagram.maxLabel) return whole;
    leaveOut(line, whole.substring(AiDiagram.maxLabel));
    return whole.substring(0, AiDiagram.maxLabel);
  }
}

const int maxQuoted = 40;

LayoutFlow? flowWord(String? word) => switch (word) {
  'TB' || 'TD' => LayoutFlow.down,
  'BT' => LayoutFlow.up,
  'LR' => LayoutFlow.right,
  'RL' => LayoutFlow.left,
  _ => null,
};

String shortPart(String s, [int max = maxQuoted]) {
  final t = s.trim().replaceAll(RegExp(r'\s+'), ' ');
  return t.length > max ? '${t.substring(0, max)}…' : t;
}

String unquoted(String s) =>
    s.length >= 2 &&
        ((s.startsWith('"') && s.endsWith('"')) ||
            (s.startsWith("'") && s.endsWith("'")))
    ? s.substring(1, s.length - 1)
    : s;

String mermaidLabel(String raw, {bool code = false, bool breaks = false}) {
  final newLine = breaks ? '\n' : ' ';
  var s = raw.trim();
  s = unquoted(s);
  if (s.length >= 2 && s.startsWith('`') && s.endsWith('`')) {
    s = s.substring(1, s.length - 1).replaceAll('**', '');
  }
  s = s
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), newLine)
      .replaceAll(r'\n', newLine);
  if (!code) s = s.replaceAll(RegExp('<[^<>]{1,80}>'), '');
  s = s.replaceAllMapped(RegExp('[#&]([A-Za-z]+|#?[0-9]{1,7});'), (m) {
    final name = m.group(1)!;
    final code = int.tryParse(name.startsWith('#') ? name.substring(1) : name);
    if (code != null) {
      return code > 31 && code <= 0x10FFFF && (code < 0xD800 || code > 0xDFFF)
          ? String.fromCharCode(code)
          : '';
    }
    return switch (name) {
      'quot' => '"',
      'amp' => '&',
      'lt' => '<',
      'gt' => '>',
      'nbsp' => ' ',
      'apos' => "'",
      _ => m.group(0)!,
    };
  });
  return [
    for (final line in s.split('\n'))
      line.replaceAll(RegExp(r'\s+'), ' ').trim(),
  ].join('\n').trim();
}

final RegExp _word = RegExp(r'[\p{L}\p{N}_]', unicode: true);

bool isWordAt(String s, int i) => i < s.length && _word.hasMatch(s[i]);

final RegExp onlyLooks = RegExp(
  r'^(?:classDef|class|style|linkStyle|click|hide|scale)(?![\w-])',
);
