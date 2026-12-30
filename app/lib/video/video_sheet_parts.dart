part of 'video_export_sheet.dart';

class _Preview extends StatelessWidget {
  const _Preview({required this.video, required this.time});

  final RevealVideo video;
  final ValueNotifier<double> time;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    final screen = MediaQuery.sizeOf(context).height;
    final most = (screen / 3).clamp(96.0, 220.0);
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: most),
        child: AspectRatio(
          aspectRatio: video.width / video.height,
          child: DecoratedBox(
            key: const ValueKey('video:preview'),
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: Border.all(color: t.border),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: RepaintBoundary(
                child: CustomPaint(painter: RevealVideoPainter(video, time)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: BoardSpace.xs),
    child: Text(
      text,
      style: BoardType.of(
        context,
      ).footnote.copyWith(color: BoardTheme.of(context).textMuted),
    ),
  );
}

class _Caption extends StatelessWidget {
  const _Caption(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    style: BoardType.of(
      context,
    ).subhead.copyWith(color: BoardTheme.of(context).textMuted),
  );
}

class _Bar extends StatelessWidget {
  const _Bar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: SizedBox(
        height: 6,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: t.fill),
            FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: value.clamp(0.0, 1.0),
              child: ColoredBox(color: t.accent),
            ),
          ],
        ),
      ),
    );
  }
}

class _Chips extends StatelessWidget {
  const _Chips({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) =>
      Wrap(spacing: BoardSpace.s, runSpacing: BoardSpace.s, children: children);
}

class _Chip extends StatelessWidget {
  const _Chip({
    super.key,
    required this.label,
    required this.selected,
    required this.onPressed,
    this.locked = false,
    this.swatch,
  });

  final String label;
  final bool selected;
  final bool locked;
  final Color? swatch;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    const shape = StadiumBorder();
    return BoardPressable(
      onPressed: onPressed,
      selected: selected,
      semanticLabel: label,
      shape: shape,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: selected ? t.selected : t.fill,
          shape: StadiumBorder(
            side: BorderSide(
              color: selected ? t.accent : t.border,
              width: selected ? 2 : 1,
            ),
          ),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: BoardSpace.m,
              vertical: BoardSpace.xs,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (swatch != null) ...[
                  _Dot(color: swatch!, size: 16),
                  const SizedBox(width: BoardSpace.xs),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BoardType.of(
                      context,
                    ).subhead.copyWith(color: t.text),
                  ),
                ),
                if (locked) ...[
                  const SizedBox(width: BoardSpace.xs),
                  const BoardLockBadge(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(
      color: color,
      shape: CircleBorder(
        side: BorderSide(color: BoardTheme.of(context).border),
      ),
    ),
    child: SizedBox.square(dimension: size),
  );
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    super.key,
    required this.label,
    required this.color,
    required this.selected,
    required this.onPressed,
    this.locked = false,
  });

  final String label;
  final Color? color;
  final bool selected;
  final bool locked;
  final VoidCallback onPressed;

  static const double extent = 44;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    return BoardPressable(
      onPressed: onPressed,
      selected: selected,
      semanticLabel: label,
      shape: const CircleBorder(),
      child: SizedBox.square(
        dimension: extent,
        child: Stack(
          alignment: Alignment.center,
          children: [
            DecoratedBox(
              decoration: ShapeDecoration(
                shape: CircleBorder(
                  side: BorderSide(
                    color: selected ? t.accent : const Color(0x00000000),
                    width: 2,
                  ),
                ),
              ),
              child: const SizedBox.square(dimension: extent - 4),
            ),
            if (color case final c?)
              _Dot(color: c, size: extent - 14)
            else
              Icon(LucideIcons.ban, size: extent - 16, color: t.textMuted),
            if (locked)
              const Align(
                alignment: AlignmentDirectional.bottomEnd,
                child: BoardLockBadge(),
              ),
          ],
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.locked = false,
  });

  final String label;
  final bool value;
  final bool locked;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () => onChanged(!value),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: _row(context),
    ),
  );

  Widget _row(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: BoardType.of(
            context,
          ).callout.copyWith(color: BoardTheme.of(context).text),
        ),
      ),
      if (locked) ...[
        const BoardLockBadge(),
        const SizedBox(width: BoardSpace.s),
      ],
      BoardSwitch(value: value, onChanged: onChanged, semanticLabel: label),
    ],
  );
}
