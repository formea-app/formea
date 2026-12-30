library;

import 'dart:async';

import 'package:board_core/board_core.dart';
import 'package:board_ui/board_ui.dart';
import 'package:flutter/cupertino.dart' show CupertinoActivityIndicator;
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../l10n/generated/app_l10n.dart';
import '../plan/plus_pill.dart';
import '../session/document_session.dart';
import 'shell_controller.dart';

const List<Color> aiOrbColors = [
  Color(0xFF2F6BFF),
  Color(0xFF8E4EC6),
  Color(0xFFE93D82),
];

class WorkspaceAiButton extends StatelessWidget {
  const WorkspaceAiButton({
    super.key,
    required this.shell,
    required this.session,
    this.large = false,
  });

  final ShellController shell;

  final DocumentSession session;

  final bool large;

  static const double barDiameter = 34, phoneDiameter = 48;

  Future<void> _run() {
    if (shell.canCompleteWithAi(session)) return shell.completeWithAi(session);
    if (shell.canOrganizeWithAi(session)) return shell.organizeWithAi(session);
    return shell.createWithAi(session);
  }

  static double extent(BuildContext context, {bool large = false}) {
    final d = large ? phoneDiameter : barDiameter;
    final target = BoardDensity.of(context).minTarget;
    return d > target ? d : target;
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: shell.aiPreparing,
    builder: (context, preparing, _) => _face(context, preparing),
  );

  Widget _face(BuildContext context, bool preparing) {
    final l = AppL10n.of(context);
    final d = large ? phoneDiameter : barDiameter;
    final glyph = large ? 22.0 : 17.0;
    return ChromeButton(
      key: const ValueKey('workspace:ai'),
      tooltip: l.aiBarTooltip,
      semanticLabel: l.aiBarLabel,
      round: true,
      width: extent(context, large: large),
      onPressed: preparing ? null : () => unawaited(_run()),
      child: AiOrb(
        diameter: d,
        child: preparing
            ? SizedBox.square(
                key: const ValueKey('workspace:ai:preparing'),
                dimension: glyph,
                child: const CupertinoActivityIndicator(
                  radius: 8,
                  color: Color(0xFFFFFFFF),
                ),
              )
            : Icon(
                LucideIcons.sparkles,
                size: glyph,
                color: const Color(0xFFFFFFFF),
              ),
      ),
    );
  }
}

class AiOrb extends StatelessWidget {
  const AiOrb({super.key, required this.diameter, required this.child});

  final double diameter;

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: diameter,
    height: diameter,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: aiOrbColors,
      ),
      boxShadow: [
        BoxShadow(
          color: aiOrbColors[1].withValues(alpha: 0.35),
          blurRadius: diameter / 4,
          offset: Offset(0, diameter / 16),
        ),
      ],
    ),
    child: child,
  );
}

class WorkspacePhoneCorner extends StatelessWidget {
  const WorkspacePhoneCorner({
    super.key,
    required this.shell,
    required this.session,
  });

  final ShellController shell;

  final DocumentSession session;

  static const double maxTextScale = 1.2;

  static const double _zoomPerScale = 70, _pageHalfPerScale = 36;

  @override
  Widget build(BuildContext context) {
    final plan = shell.services.plan;
    final media = MediaQuery.of(context);
    final scale = media.textScaler.scale(1);
    return MediaQuery(
      data: media.copyWith(
        textScaler: media.textScaler.clamp(maxScaleFactor: maxTextScale),
      ),
      child: ListenableBuilder(
        listenable: plan,
        builder: (context, _) {
          final plus = PlusPill.shows(plan);
          final ai = shell.offersAi;
          if (!plus && !ai) return const SizedBox.shrink();
          return LayoutBuilder(
            builder: (context, box) {
              final style = plus
                  ? _plusStyle(context, box.maxWidth, scale, ai: ai)
                  : PlusPillStyle.compact;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (plus)
                    GlassCapsule(
                      children: [
                        PlusPill(
                          plan: plan,
                          id: 'workspace:plus',
                          style: style,
                        ),
                      ],
                    ),
                  if (plus && ai) const SizedBox(width: BoardSpace.xs),
                  if (ai)
                    WorkspaceAiButton(
                      shell: shell,
                      session: session,
                      large: true,
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  PlusPillStyle _plusStyle(
    BuildContext context,
    double width,
    double scale, {
    required bool ai,
  }) {
    const gap = BoardSpace.s;
    final notebook = session.controller.profile.id == BoardProfile.notebook;
    final taken = notebook
        ? width / 2 + _pageHalfPerScale * scale
        : _zoomPerScale * scale;
    final room = width - taken - gap - BoardSpace.xs;
    final aiWidth = ai
        ? WorkspaceAiButton.extent(context, large: true) + BoardSpace.xs
        : 0.0;
    final compact = PlusPill.extent(context, style: PlusPillStyle.compact);
    return aiWidth + compact <= room
        ? PlusPillStyle.compact
        : PlusPillStyle.glyph;
  }
}
