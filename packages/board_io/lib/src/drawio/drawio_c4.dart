library;

import 'drawio_model.dart';
import 'drawio_shapes.dart';
import 'drawio_style.dart';

const Set<String> _plain = {
  'rectangle',
  'label',
  'cylinder',
  'cylinder2',
  'cylinder3',
};

final RegExp _notLetters = RegExp('[^a-z]');

ShapeMapping? mapC4(RawCell c, DrawioStyle s, String name) {
  if (name == 'mxgraph.c4.person' || name == 'mxgraph.c4.person2') {
    return const ShapeMapping('c4.person');
  }
  if (name.startsWith('mxgraph.c4.webBrowserContainer')) {
    return const ShapeMapping('c4.container', approximate: true);
  }
  if (!_plain.contains(name)) return null;
  final type = (c.attributes['c4Type'] ?? '').toLowerCase().replaceAll(
    _notLetters,
    '',
  );
  if (type.isEmpty) return null;
  if (type.endsWith('boundary')) return const ShapeMapping('c4.boundary');
  if (type.startsWith('person')) return const ShapeMapping('c4.person');
  if (type.startsWith('softwaresystem') || type == 'system') {
    return ShapeMapping(_isGrey(s) ? 'c4.externalSystem' : 'c4.system');
  }
  if (type.startsWith('container')) {
    return ShapeMapping(
      name.startsWith('cylinder') ? 'c4.database' : 'c4.container',
    );
  }
  if (type.startsWith('component')) return const ShapeMapping('c4.component');
  return null;
}

bool _isGrey(DrawioStyle s) {
  final fill = parseDrawioColor(s['fillColor']).color;
  if (fill == null) return false;
  final channels = [fill.red, fill.green, fill.blue]..sort();
  return channels.last - channels.first <= channels.last * 0.2;
}
