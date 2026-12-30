library;

import 'package:flutter/widgets.dart';

import '../widgets/surfaces.dart';

@immutable
final class BarItem {
  const BarItem({
    required this.child,
    required this.width,
    required this.group,
    required this.rank,
    this.command,
  });

  final Widget child;

  final double width;

  final int group;

  final int rank;

  final String? command;
}

({List<BarItem> shown, List<BarItem> hidden}) fitBar(
  List<BarItem> items, {
  required double width,
  required double more,
}) {
  final byRank = [...items]..sort((a, b) => a.rank.compareTo(b.rank));
  final groups = <int>{};
  final kept = <BarItem>{};
  var used = more;
  for (final item in byRank) {
    final rule = groups.contains(item.group) ? 0.0 : BarDivider.extent;
    if (used + rule + item.width > width) break;
    used += rule + item.width;
    groups.add(item.group);
    kept.add(item);
  }
  return (
    shown: [
      for (final i in items)
        if (kept.contains(i)) i,
    ],
    hidden: [
      for (final i in items)
        if (!kept.contains(i)) i,
    ],
  );
}
