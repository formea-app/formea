library;

enum EraserSize {
  small('small', 10),

  medium('medium', 24),

  large('large', 52);

  const EraserSize(this.id, this.diameterPx);

  final String id;

  final double diameterPx;
}

final class EraserChoice {
  const EraserChoice({
    this.size = EraserSize.medium,
    this.wholeStrokes = false,
    this.highlighterOnly = false,
  });

  final EraserSize size;

  final bool wholeStrokes;

  final bool highlighterOnly;

  EraserChoice copyWith({
    EraserSize? size,
    bool? wholeStrokes,
    bool? highlighterOnly,
  }) => EraserChoice(
    size: size ?? this.size,
    wholeStrokes: wholeStrokes ?? this.wholeStrokes,
    highlighterOnly: highlighterOnly ?? this.highlighterOnly,
  );

  Map<String, Object?> toJson() => {
    'size': size.id,
    'whole': wholeStrokes,
    'highlighter': highlighterOnly,
  };

  static EraserChoice fromJson(Object? json) {
    if (json is! Map<String, Object?>) return const EraserChoice();
    return EraserChoice(
      size: EraserSize.values.firstWhere(
        (s) => s.id == json['size'],
        orElse: () => EraserSize.medium,
      ),
      wholeStrokes: json['whole'] == true,
      highlighterOnly: json['highlighter'] == true,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is EraserChoice &&
      other.size == size &&
      other.wholeStrokes == wholeStrokes &&
      other.highlighterOnly == highlighterOnly;

  @override
  int get hashCode => Object.hash(size, wholeStrokes, highlighterOnly);
}
