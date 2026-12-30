library;

import 'package:xml/xml.dart' show XmlException;
import 'package:xml/xml_events.dart';

import '../drawio/entities.dart';

final class SvgElement {
  SvgElement(this.name, this.attributes, this.parent);

  final String name;

  final Map<String, String> attributes;

  final SvgElement? parent;

  final List<SvgElement> children = [];

  final StringBuffer text = StringBuffer();

  bool get isForeign => name.contains(':');

  String? operator [](String attribute) => attributes[attribute];

  String? get localHref {
    final h = (attributes['href'] ?? attributes['xlink:href'])?.trim();
    if (h == null || !h.startsWith('#') || h.length < 2) return null;
    return h.substring(1);
  }
}

final class SvgTreeException implements Exception {
  const SvgTreeException(this.message);

  final String message;

  @override
  String toString() => 'SvgTreeException: $message';
}

SvgElement parseSvgTree(String source, {int maxElements = 50000}) {
  SvgElement? root;
  SvgElement? current;
  var count = 0;
  try {
    final events = parseEvents(
      source,
      entityMapping: const SafeXmlEntities(),
      validateNesting: true,
      validateDocument: true,
    );
    for (final e in events) {
      switch (e) {
        case XmlStartElementEvent():
          if (++count > maxElements) {
            throw const SvgTreeException('too many elements');
          }
          var name = e.name;
          if (name.startsWith('svg:')) name = name.substring(4);
          final el = SvgElement(name, {
            for (final a in e.attributes) a.name: a.value,
          }, current);
          if (current == null) {
            if (root != null) throw const SvgTreeException('two roots');
            root = el;
          } else {
            current.children.add(el);
          }
          if (!e.isSelfClosing) current = el;
        case XmlEndElementEvent():
          current = current?.parent;
        case XmlTextEvent():
          current?.text.write(e.value);
        case XmlCDATAEvent():
          current?.text.write(e.value);
        default:
          break;
      }
    }
  } on XmlException catch (e) {
    throw SvgTreeException('not well-formed XML: ${e.message}');
  }
  final r = root;
  if (r == null || r.name != 'svg') {
    throw const SvgTreeException('no <svg> root element');
  }
  return r;
}

const Set<String> svgSilentElements = {
  'defs',
  'title',
  'desc',
  'metadata',
  'style',
  'script',
  'linearGradient',
  'radialGradient',
  'clipPath',
  'mask',
  'pattern',
  'symbol',
  'marker',
  'filter',
  'font',
  'font-face',
  'cursor',
  'view',
  'animate',
  'animateTransform',
  'animateMotion',
  'set',
};

bool paintsByItself(SvgElement e) =>
    !e.isForeign && !svgSilentElements.contains(e.name);
