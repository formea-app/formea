library;

import 'package:board_core/board_core.dart';

final class SequenceDiagram {
  const SequenceDiagram({
    required this.title,
    required this.participants,
    required this.steps,
  });

  final String title;

  final List<SequenceParticipant> participants;

  final List<SequenceStep> steps;

  int get elements =>
      participants.length +
      _count(steps, (s) => s is SequenceNote || s is SequenceFrame);

  int get messages => _count(steps, (s) => s is SequenceMessage);

  static int _count(
    List<SequenceStep> steps,
    bool Function(SequenceStep s) test,
  ) {
    var n = 0;
    for (final s in steps) {
      if (test(s)) n++;
      if (s is SequenceFrame) {
        for (final part in s.parts) {
          n += _count(part.steps, test);
        }
      }
    }
    return n;
  }
}

typedef SequenceParticipant = ({
  String id,
  String label,

  bool person,

  String group,

  bool created,
});

sealed class SequenceStep {
  const SequenceStep();
}

final class SequenceMessage extends SequenceStep {
  const SequenceMessage(
    this.from,
    this.to,
    this.text, {
    this.dashed = false,
    this.start = Marker.none,
    this.end = Marker.none,
    this.opens = false,
    this.closes = false,
    this.destroys = '',
  });

  final String from, to;

  final String text;

  final bool dashed;

  final Marker start, end;

  final bool opens;

  final bool closes;

  final String destroys;
}

final class SequenceActivation extends SequenceStep {
  const SequenceActivation(this.participant, {required this.open});

  final String participant;

  final bool open;
}

enum SequenceSide { left, right, over }

final class SequenceNote extends SequenceStep {
  const SequenceNote(this.side, this.first, this.last, this.text);

  final SequenceSide side;

  final String first, last;

  final String text;
}

final class SequenceFrame extends SequenceStep {
  const SequenceFrame(this.kind, this.parts);

  final String kind;

  final List<({String guard, List<SequenceStep> steps})> parts;
}
