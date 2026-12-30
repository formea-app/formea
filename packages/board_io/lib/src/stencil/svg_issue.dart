library;

import 'pack_art.dart';

enum SvgIssueKind {
  malformed(SvgIssueSeverity.error),

  noSize(SvgIssueSeverity.error),

  tooLarge(SvgIssueSeverity.error),

  empty(SvgIssueSeverity.error),

  text(SvgIssueSeverity.unsupported),

  image(SvgIssueSeverity.unsupported),

  foreignObject(SvgIssueSeverity.unsupported),

  filter(SvgIssueSeverity.unsupported),

  mask(SvgIssueSeverity.unsupported),

  pattern(SvgIssueSeverity.unsupported),

  clipShape(SvgIssueSeverity.unsupported),

  dash(SvgIssueSeverity.unsupported),

  marker(SvgIssueSeverity.unsupported),

  blendMode(SvgIssueSeverity.unsupported),

  element(SvgIssueSeverity.unsupported),

  cssSelector(SvgIssueSeverity.unsupported),

  groupOpacity(SvgIssueSeverity.approximated),

  gradientShape(SvgIssueSeverity.approximated),

  gradientFocus(SvgIssueSeverity.approximated),

  gradientSpread(SvgIssueSeverity.approximated),

  strokeScale(SvgIssueSeverity.approximated),

  strokeShape(SvgIssueSeverity.approximated),

  vectorEffect(SvgIssueSeverity.approximated),

  clipStroke(SvgIssueSeverity.approximated);

  const SvgIssueKind(this.severity);

  final SvgIssueSeverity severity;
}

enum SvgIssueSeverity { error, unsupported, approximated }

final class SvgIssue {
  const SvgIssue(this.kind, [this.detail = '']);

  final SvgIssueKind kind;

  final String detail;

  @override
  String toString() => detail.isEmpty ? kind.name : '${kind.name} ($detail)';
}

final class CompiledArt {
  const CompiledArt({
    required this.width,
    required this.height,
    required this.layers,
    required this.issues,
  });

  final double width;

  final double height;

  final List<ArtLayer> layers;

  final List<SvgIssue> issues;

  bool get ok =>
      layers.isNotEmpty &&
      !issues.any((i) => i.kind.severity == SvgIssueSeverity.error);
}
