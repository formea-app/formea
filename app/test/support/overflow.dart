library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

List<String> overflowingFlexes(WidgetTester tester) {
  final out = <String>[];
  for (final e in find.byWidgetPredicate((w) => w is Flex).evaluate()) {
    final r = e.renderObject;
    if (r is RenderFlex && r.toStringShort().contains('OVERFLOWING')) {
      out.add(e.debugGetCreatorChain(12));
    }
  }
  return out;
}
