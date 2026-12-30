library;

import 'package:board_core/board_core.dart';
import 'package:board_editor/board_editor.dart';
import 'package:board_shapes/board_shapes.dart';
import 'package:flutter/foundation.dart';

@immutable
final class NotebookSetup {
  const NotebookSetup({
    this.title = '',
    this.size = PaperSize.a4,
    this.landscape = false,
    this.template = 'ruled.wide',
    this.paperColor = ColorValue.white,
    this.cover = 'plain',
    this.coverColor,
  });

  factory NotebookSetup.defaults({String title = ''}) {
    final d = ProfileSpec.notebook.pageDefaults;
    final template = d[K.paper];
    final w = d[K.paperW], h = d[K.paperH];
    var size = PaperSize.a4;
    for (final s in PaperSize.all) {
      if (w is num && h is num && _same(s.width, w) && _same(s.height, h)) {
        size = s;
      }
    }
    return NotebookSetup(
      title: title,
      size: size,
      template: template is String ? template : PaperTemplates.blank,
    );
  }

  final String title;

  final PaperSize size;

  final bool landscape;

  final String template;

  final ColorValue paperColor;

  final String? cover;

  final ColorValue? coverColor;

  Vec2 get paperSize => size.size(landscape: landscape);

  String? get paperTemplate =>
      template == PaperTemplates.blank ? null : template;

  Map<String, Object?> get pageProps {
    final s = paperSize;
    return {
      K.paperW: s.x,
      K.paperH: s.y,
      K.paper: paperTemplate,
      K.bg: paperColor.toHex(),
      K.paperAsset: null,
      K.paperAssetPage: null,
    };
  }

  NotebookSetup copyWith({
    String? title,
    PaperSize? size,
    bool? landscape,
    String? template,
    ColorValue? paperColor,
    String? cover,
    bool noCover = false,
    ColorValue? coverColor,
    bool designColor = false,
  }) => NotebookSetup(
    title: title ?? this.title,
    size: size ?? this.size,
    landscape: landscape ?? this.landscape,
    template: template ?? this.template,
    paperColor: paperColor ?? this.paperColor,
    cover: noCover ? null : cover ?? this.cover,
    coverColor: designColor ? null : coverColor ?? this.coverColor,
  );

  @override
  bool operator ==(Object other) =>
      other is NotebookSetup &&
      other.title == title &&
      other.size.id == size.id &&
      other.landscape == landscape &&
      other.template == template &&
      other.paperColor == paperColor &&
      other.cover == cover &&
      other.coverColor == coverColor;

  @override
  int get hashCode => Object.hash(
    title,
    size.id,
    landscape,
    template,
    paperColor,
    cover,
    coverColor,
  );

  @override
  String toString() =>
      'NotebookSetup($title, ${size.id}${landscape ? ' landscape' : ''}, '
      '$template on ${paperColor.toHex()}, cover $cover '
      '${coverColor?.toHex() ?? 'own colour'})';
}

bool _same(num a, num b) => (a - b).abs() < 0.5;
