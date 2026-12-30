library;

import 'dart:math' as math;

import 'package:board_ui/board_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../brand.dart';
import '../l10n/generated/app_l10n.dart';
import 'plan.dart';
import 'plan_store.dart';
import 'plus_benefits.dart';

sealed class PlusWelcomeExit {
  const PlusWelcomeExit();
}

final class PlusWelcomeStart extends PlusWelcomeExit {
  const PlusWelcomeStart();
}

final class PlusWelcomeTry extends PlusWelcomeExit {
  const PlusWelcomeTry(this.route);

  final PlusBenefitRoute route;
}

Future<PlusWelcomeExit> showPlusWelcome(
  BuildContext context,
  PlanStore plan,
) async {
  final navigator = Navigator.of(context);
  final fullScreen =
      BoardDensity.of(context).isTouch &&
      MediaQuery.sizeOf(context).width < BoardLayout.mediumMin;
  final PlusWelcomeExit? exit;
  if (fullScreen) {
    final themes = InheritedTheme.capture(from: context, to: navigator.context);
    exit = await navigator.push(
      PageRouteBuilder<PlusWelcomeExit>(
        transitionDuration: const Duration(milliseconds: 250),
        pageBuilder: (_, _, _) =>
            themes.wrap(PlusWelcome(plan: plan, fullScreen: true)),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  } else {
    exit = await showBoardSheet<PlusWelcomeExit>(
      context: context,
      size: BoardSheetSize.content,
      presentation: BoardSheetPresentation.dialog,
      builder: (_) => PlusWelcome(plan: plan),
    );
  }
  final answer = exit ?? const PlusWelcomeStart();
  if (answer case PlusWelcomeTry(:final route)) plan.tries?.tryIt(route);
  return answer;
}

class PlusWelcome extends StatelessWidget {
  const PlusWelcome({super.key, required this.plan, this.fullScreen = false});

  final PlanStore plan;

  final bool fullScreen;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final t = BoardTheme.of(context);
    final type = BoardType.of(context);
    final tries = plan.tries;
    final top = Padding(
      padding: const EdgeInsets.fromLTRB(
        BoardSpace.l,
        BoardSpace.l,
        BoardSpace.l,
        BoardSpace.m,
      ),
      child: Column(
        children: [
          const SizedBox(
            height: 96,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(child: PlusSparkles()),
                _Seal(),
              ],
            ),
          ),
          const SizedBox(height: BoardSpace.m),
          Text(
            l.plusWelcomeTitle(AppBrand.plusName),
            key: const ValueKey('plusWelcome:title'),
            textAlign: TextAlign.center,
            style: type.title2.copyWith(color: t.text),
          ),
          const SizedBox(height: BoardSpace.xs),
          Text(
            l.plusWelcomeBody,
            textAlign: TextAlign.center,
            style: type.callout.copyWith(color: t.textMuted),
          ),
        ],
      ),
    );
    final list = Padding(
      padding: const EdgeInsets.symmetric(horizontal: BoardSpace.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final b in plusBenefits(l, plan))
            PlusBenefitRow(
              key: ValueKey('plusWelcome:benefit:${b.kind.name}'),
              b,
              trailing: tries != null && tries.canTry(plusBenefitRoute(b.kind))
                  ? BoardButton(
                      key: ValueKey('plusWelcome:try:${b.kind.name}'),
                      label: l.plusTryIt,
                      style: BoardButtonStyle.tinted,
                      size: BoardButtonSize.small,
                      onPressed: () => Navigator.of(
                        context,
                      ).pop(PlusWelcomeTry(plusBenefitRoute(b.kind))),
                    )
                  : null,
            ),
        ],
      ),
    );
    final start = Padding(
      padding: const EdgeInsets.fromLTRB(
        BoardSpace.l,
        BoardSpace.s,
        BoardSpace.l,
        BoardSpace.m,
      ),
      child: BoardButton(
        key: const ValueKey('plusWelcome:start'),
        label: l.plusWelcomeStart,
        expand: true,
        onPressed: () => Navigator.of(context).pop(const PlusWelcomeStart()),
      ),
    );
    final body = Column(
      mainAxisSize: fullScreen ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [top, list],
            ),
          ),
        ),
        start,
      ],
    );
    if (!fullScreen) return body;
    return ColoredBox(
      color: t.raised,
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: body,
          ),
        ),
      ),
    );
  }
}

class _Seal extends StatelessWidget {
  const _Seal();

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: t.accent.withValues(alpha: 0.15),
        shape: const CircleBorder(),
      ),
      child: SizedBox.square(
        dimension: 64,
        child: Icon(LucideIcons.sparkles, size: 30, color: t.accent),
      ),
    );
  }
}

class PlusSparkles extends StatefulWidget {
  const PlusSparkles({super.key});

  static const Duration duration = Duration(milliseconds: 1400);

  @override
  State<PlusSparkles> createState() => _PlusSparklesState();
}

class _PlusSparklesState extends State<PlusSparkles>
    with SingleTickerProviderStateMixin {
  late final AnimationController _play = AnimationController(
    vsync: this,
    duration: PlusSparkles.duration,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _play.value = 1;
    } else {
      _play.forward();
    }
  }

  @override
  void dispose() {
    _play.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      painter: _SparklesPainter(
        progress: _play,
        color: BoardTheme.of(context).accent,
      ),
    ),
  );
}

class _SparklesPainter extends CustomPainter {
  _SparklesPainter({required this.progress, required this.color})
    : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  static const int count = 14;

  static final List<(double, double, double)> _stars = () {
    final random = math.Random(7);
    return [
      for (var i = 0; i < count; i++)
        (
          2 * math.pi * i / count + random.nextDouble() * 0.4,
          0.45 + random.nextDouble() * 0.5,
          3 + random.nextDouble() * 4,
        ),
    ];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final p = progress.value;
    final center = size.center(Offset.zero);
    final reach = size.width / 2;
    final paint = Paint()..style = PaintingStyle.fill;
    for (final (i, (angle, distance, radius)) in _stars.indexed) {
      final start = i / count * 0.5;
      final local = ((p - start) / 0.5).clamp(0.0, 1.0);
      if (local == 0) continue;
      final grow = Curves.easeOutBack.transform(local);
      final d = math.min(reach, 120.0) * distance * (0.6 + 0.4 * local);
      final at = center.translate(
        math.cos(angle) * d,
        math.sin(angle) * d * 0.55 - 6 * local,
      );
      paint.color = color.withValues(alpha: 0.35 + 0.45 * (1 - local / 2));
      _star(canvas, at, radius * grow, paint);
    }
  }

  void _star(Canvas canvas, Offset at, double r, Paint paint) {
    if (r <= 0) return;
    final w = r * 0.28;
    final path = Path()
      ..moveTo(at.dx, at.dy - r)
      ..quadraticBezierTo(at.dx + w, at.dy - w, at.dx + r, at.dy)
      ..quadraticBezierTo(at.dx + w, at.dy + w, at.dx, at.dy + r)
      ..quadraticBezierTo(at.dx - w, at.dy + w, at.dx - r, at.dy)
      ..quadraticBezierTo(at.dx - w, at.dy - w, at.dx, at.dy - r)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_SparklesPainter old) =>
      old.color != color || old.progress != progress;
}
