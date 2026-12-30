library;

import 'package:board_core/board_core.dart';

abstract interface class OutgoingFilter {
  List<Set<NodeId>> besides(Document document, List<Op> ops);

  List<Op> outgoing(Document document, List<Op> ops, Set<NodeId> also);

  List<Set<NodeId>> confirmed(Document document, List<Op> ops);
}
