library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';
import 'package:board_io/src/container/deflate.dart';
import 'package:board_io/src/drawio/drawio_original.dart';

const Set<String> allMappedIds = {
  'basic.rect',
  'basic.roundRect',
  'basic.text',
  'basic.ellipse',
  'basic.diamond',
  'basic.triangle',
  'basic.hexagon',
  'basic.parallelogram',
  'basic.trapezoid',
  'basic.cylinder',
  'basic.cloud',
  'basic.chevron',
  'basic.callout',
  'basic.cube',
  'basic.arrow',
  'basic.doubleArrow',
  'basic.cross',
  'basic.braceLeft',
  'basic.star',
  'basic.pentagon',
  'basic.octagon',
  'flow.database',
  'flow.predefinedProcess',
  'flow.document',
  'flow.card',
  'flow.storedData',
  'flow.internalStorage',
  'flow.delay',
  'flow.display',
  'flow.manualInput',
  'flow.offPage',
  'flow.or',
  'flow.summing',
  'flow.process',
  'flow.decision',
  'flow.terminator',
  'flow.data',
  'flow.multiDocument',
  'flow.preparation',
  'flow.manualOperation',
  'flow.connector',
  'flow.merge',
  'flow.annotation',
  'uml.note',
  'uml.actor',
  'uml.lifeline',
  'uml.frame',
  'uml.boundary',
  'uml.control',
  'uml.entity',
  'uml.providedInterface',
  'uml.requiredInterface',
  'uml.component',
  'uml.package',
  'uml.class',
  'net.user',
  'net.zone',
  'er.entity',
  'c4.person',
  'c4.system',
  'c4.externalSystem',
  'c4.container',
  'c4.component',
  'c4.database',
  'c4.boundary',
};

final Set<String> awsIds = IdsLock.decode(
  File('../../tools/stencil_pack/recipes/aws/ids.lock').readAsStringSync(),
).allIds;

final class FakeShapes implements ShapeRegistry {
  FakeShapes([Set<String>? ids]) : ids = ids ?? allMappedIds;

  final Set<String> ids;

  @override
  bool has(String id) => ids.contains(id);

  @override
  ShapeDef resolve(String id) =>
      throw UnsupportedError('the importer must not resolve definitions');

  @override
  ShapeDef get fallback =>
      throw UnsupportedError('the importer must not resolve definitions');

  @override
  List<ShapeLibrary> get libraries =>
      throw UnsupportedError('the importer must not list libraries');
}

String fixture(String name) => File('test/fixtures/$name').readAsStringSync();

ImportResult importXml(
  String xml, {
  Set<String>? shapes,
  Iterable<String> iconIds = const [],
}) => DrawioImporter.import(
  xml,
  shapes: FakeShapes(shapes),
  ids: SequentialIdGenerator(),
  iconIds: iconIds,
);

ImportResult importFixture(
  String name, {
  Set<String>? shapes,
  Iterable<String> iconIds = const [],
}) => importXml(fixture(name), shapes: shapes, iconIds: iconIds);

String? originalOf(Node node) => OriginalCell.of(node)?.xml;

String compressPage(String xml) => base64.encode(
  deflateRaw(Uint8List.fromList(latin1.encode(Uri.encodeComponent(xml)))),
);

extension ImportedDocument on Document {
  List<Node> onPage(int page) =>
      descendantsOf(pages[page].id).toList(growable: false);

  ShapeNode shapeWithText(String text, {int page = 0}) =>
      onPage(page).whereType<ShapeNode>().singleWhere(
        (n) => n.text.plainText == text,
        orElse: () => throw StateError('no shape labelled "$text"'),
      );

  ConnectorNode connectorWithText(String text, {int page = 0}) =>
      onPage(page).whereType<ConnectorNode>().singleWhere(
        (n) => n.text.plainText == text,
        orElse: () => throw StateError('no connector labelled "$text"'),
      );

  List<T> all<T extends Node>({int page = 0}) =>
      onPage(page).whereType<T>().toList(growable: false);
}

List<ImportWarning> warningsOf(ImportResult result, ImportWarningKind kind) => [
  for (final w in result.warnings)
    if (w.kind == kind) w,
];

bool hasWarning(
  ImportResult result,
  ImportWarningKind kind, [
  String? detail,
]) => result.warnings.any(
  (w) => w.kind == kind && (detail == null || w.detail == detail),
);
