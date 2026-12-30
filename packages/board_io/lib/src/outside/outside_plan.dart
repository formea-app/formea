library;

import 'package:board_core/board_core.dart';

import '../container/board_file.dart';
import 'outside_content.dart';
import 'outside_limits.dart';
import 'outside_notice.dart';
import 'remote.dart';

final class OutsideOptions {
  const OutsideOptions({
    required this.viewportWidth,
    required this.viewportHeight,
    this.profile = BoardProfile.board,
    this.maxTextWidth = OutsideLimits.defaultMaxTextWidth,
    this.plainTextOnly = false,
    this.textProps,
    this.measurer,
  });

  final BoardProfile profile;

  final Map<String, Object?>? textProps;

  final double maxTextWidth;

  final double viewportWidth;

  final double viewportHeight;

  final bool plainTextOnly;

  final TextMeasurer? measurer;
}

final class OutsideDecision {
  const OutsideDecision({
    required this.item,
    required this.rule,
    this.passedOver = const [],
  });

  final int item;

  final int rule;

  final List<int> passedOver;

  @override
  bool operator ==(Object other) =>
      other is OutsideDecision &&
      other.item == item &&
      other.rule == rule &&
      _sameInts(other.passedOver, passedOver);

  @override
  int get hashCode => Object.hash(item, rule, Object.hashAll(passedOver));

  @override
  String toString() =>
      'OutsideDecision(item $item → rule $rule'
      '${passedOver.isEmpty ? '' : ', passed over $passedOver'})';
}

bool _sameInts(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

final class OutsidePlan {
  OutsidePlan({
    List<Json> nodes = const [],
    Map<String, AssetBlob> assets = const {},
    List<String> borrowedAssets = const [],
    List<RemoteImage> remote = const [],
    List<OutsideItem> openAsDocuments = const [],
    this.inlineText,
    List<OutsideNotice> notices = const [],
    List<OutsideDecision> decisions = const [],
  }) : nodes = List.unmodifiable(nodes),
       assets = Map.unmodifiable(assets),
       borrowedAssets = List.unmodifiable(borrowedAssets),
       remote = List.unmodifiable(remote),
       openAsDocuments = List.unmodifiable(openAsDocuments),
       notices = List.unmodifiable(notices),
       decisions = List.unmodifiable(decisions);

  final List<Json> nodes;

  final Map<String, AssetBlob> assets;

  final List<String> borrowedAssets;

  final List<RemoteImage> remote;

  final List<OutsideItem> openAsDocuments;

  final RichText? inlineText;

  final List<OutsideNotice> notices;

  final List<OutsideDecision> decisions;

  bool get isEmpty =>
      nodes.isEmpty && remote.isEmpty && openAsDocuments.isEmpty;

  @override
  String toString() =>
      'OutsidePlan(${nodes.length} nodes, ${assets.length} assets, '
      '${remote.length} remote, ${openAsDocuments.length} to open, '
      '${notices.length} notices)';
}
