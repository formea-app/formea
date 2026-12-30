library;

import '../geometry/rect2.dart';
import '../model/node.dart';
import '../text/text_measurer.dart';
import '../values/rich_text.dart';
import '../values/text.dart';
import 'scene_geometry.dart';

const double placeholderLabelSize = 11;

const double placeholderLabelPadding = 4;

({Rect2 box, String label, bool centred}) missingShapeBox(
  ShapeNode node,
  SceneGeometry scene,
) {
  final def = scene.shapes.resolve(node.shape);
  final box = scene.shapeGeometry(node).outline.bounds;
  if (identical(def, scene.shapes.fallback)) {
    return (box: box, label: node.shape, centred: false);
  }
  return (
    box: box,
    label: _fits(def.name, box, scene.textMeasurer) ? def.name : '',
    centred: true,
  );
}

bool _fits(String name, Rect2 box, TextMeasurer measurer) =>
    measurer
        .layout(
          TextLayoutRequest(
            text: RichText.plain(name.replaceAll(' ', '\n')),
            style: const TextStyleSpec(fontSize: placeholderLabelSize),
          ),
        )
        .width <=
    box.width - 2 * placeholderLabelPadding;
