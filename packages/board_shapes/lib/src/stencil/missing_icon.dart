library;

import 'package:board_core/board_core.dart';

import '../custom/custom_shape.dart';
import 'stencil_shape_def.dart';

final RegExp _packId = RegExp(r'^[a-z0-9]+\.[A-Za-z0-9]+$');

final RegExp _wordStart = RegExp(
  '(?<=[a-z0-9])(?=[A-Z])|(?<=[A-Z])(?=[A-Z][a-z])',
);

ShapeDef? missingIcon(String id) =>
    _packId.hasMatch(id) && !id.startsWith('$customShapeLibraryId.')
    ? StencilShapeDef.fromLayers(
        id: id,
        name: _nameOf(id.substring(id.indexOf('.') + 1)),
        viewWidth: stencilArtSide,
        viewHeight: stencilArtSide,
        layers: const [],
      )
    : null;

final RegExp _vowel = RegExp('[aeiouy]');

final RegExp _figure = RegExp('[0-9]');

String _nameOf(String id) => [
  for (final w in id.split(_wordStart))
    if (w.length <= 3 && (w.contains(_figure) || !w.contains(_vowel)))
      w.toUpperCase()
    else
      w[0].toUpperCase() + w.substring(1),
].join(' ');
