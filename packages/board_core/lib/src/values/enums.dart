library;

enum Marker {
  none('none'),

  arrow('arrow'),

  arrowOpen('arrowOpen'),

  triangle('triangle'),

  triangleOpen('triangleOpen'),

  diamond('diamond'),

  diamondOpen('diamondOpen'),

  circle('circle'),

  circleOpen('circleOpen'),

  bar('bar'),

  crowOne('crowOne'),

  crowMany('crowMany'),

  crowOneOrMany('crowOneOrMany'),

  crowZeroOrOne('crowZeroOrOne'),

  crowZeroOrMany('crowZeroOrMany'),

  slash('slash');

  const Marker(this.id);

  final String id;

  static Marker fromId(Object? id, {Marker fallback = none}) {
    for (final v in values) {
      if (v.id == id) return v;
    }
    return fallback;
  }
}

enum RouteKind {
  straight('straight'),

  elbow('elbow'),

  curve('curve');

  const RouteKind(this.id);

  final String id;

  static RouteKind fromId(Object? id) {
    for (final v in values) {
      if (v.id == id) return v;
    }
    return straight;
  }
}

enum InkBrush {
  pen('pen'),

  marker('marker'),

  highlighter('highlighter'),

  pencil('pencil');

  const InkBrush(this.id);

  final String id;

  static InkBrush fromId(Object? id) {
    for (final v in values) {
      if (v.id == id) return v;
    }
    return pen;
  }
}

enum GridKind {
  dots('dots'),

  lines('lines'),

  none('none');

  const GridKind(this.id);

  final String id;

  static GridKind fromId(Object? id) {
    for (final v in values) {
      if (v.id == id) return v;
    }
    return dots;
  }
}

enum BoardProfile {
  board('board'),

  diagram('diagram'),

  sketch('sketch'),

  notebook('notebook');

  const BoardProfile(this.id);

  final String id;

  static BoardProfile fromId(Object? id) {
    for (final v in values) {
      if (v.id == id) return v;
    }
    return board;
  }
}
