library;

import 'package:xml/xml.dart';

const int _maxEntityLength = 32;

String? decodeNumericEntity(String body) {
  if (body.length < 2 || body.codeUnitAt(0) != 0x23) return null;
  final hex = body.codeUnitAt(1) == 0x78 || body.codeUnitAt(1) == 0x58;
  final digits = body.substring(hex ? 2 : 1);
  if (digits.isEmpty || digits.length > 8) return null;
  final value = int.tryParse(digits, radix: hex ? 16 : 10);
  if (value == null || value <= 0 || value > 0x10FFFF) return null;
  if (value >= 0xD800 && value <= 0xDFFF) return null;
  return String.fromCharCode(value);
}

String decodeReferences(String input, String? Function(String body) lookup) {
  var i = input.indexOf('&');
  if (i < 0) return input;
  final out = StringBuffer(input.substring(0, i));
  final n = input.length;
  while (i < n) {
    if (input.codeUnitAt(i) != 0x26) {
      final next = input.indexOf('&', i);
      final end = next < 0 ? n : next;
      out.write(input.substring(i, end));
      i = end;
      continue;
    }
    final limit = i + _maxEntityLength < n ? i + _maxEntityLength : n;
    var semi = -1;
    for (var j = i + 1; j < limit; j++) {
      if (input.codeUnitAt(j) == 0x3B) {
        semi = j;
        break;
      }
    }
    final value = semi > i + 1 ? lookup(input.substring(i + 1, semi)) : null;
    if (value == null) {
      out.write('&');
      i++;
    } else {
      out.write(value);
      i = semi + 1;
    }
  }
  return out.toString();
}

const Map<String, String> _xmlNamed = {
  'amp': '&',
  'lt': '<',
  'gt': '>',
  'quot': '"',
  'apos': "'",
};

final class SafeXmlEntities extends XmlDefaultEntityMapping {
  const SafeXmlEntities() : super.xml();

  @override
  String? decodeEntity(String input) =>
      _xmlNamed[input] ?? decodeNumericEntity(input);

  @override
  String decode(String input) => decodeReferences(input, decodeEntity);
}

const XmlEntityMapping _html5 = XmlDefaultEntityMapping.html5();

String decodeHtmlReferences(String input) => decodeReferences(input, (body) {
  if (body.startsWith('#')) return decodeNumericEntity(body);
  return _html5.decodeEntity(body);
});
