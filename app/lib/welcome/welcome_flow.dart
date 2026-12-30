library;

import 'dart:async';

import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';

import '../brand.dart';
import '../l10n/generated/app_l10n.dart';
import '../plan/dodo_bridge.dart';
import '../plan/plan_store.dart';
import '../plan/plus_sheet.dart';
import 'welcome_gate.dart';
import 'welcome_pages.dart';

class WelcomeFlow extends StatefulWidget {
  const WelcomeFlow({
    super.key,
    required this.plan,
    required this.onDone,
    this.offersPlus = kWelcomeOffersPlus,
  });

  final PlanStore plan;

  final VoidCallback onDone;

  final bool offersPlus;

  @override
  State<WelcomeFlow> createState() => _WelcomeFlowState();
}

class _WelcomeFlowState extends State<WelcomeFlow> {
  final PageController _pages = PageController();
  int _page = 0;

  late final bool _plusPage =
      widget.offersPlus &&
      widget.plan.sells &&
      !widget.plan.buysElsewhere &&
      widget.plan.bridge is! DodoBridge &&
      !widget.plan.isPlus;

  bool? _trial;

  int get _count => _plusPage ? 3 : 2;

  @override
  void initState() {
    super.initState();
    if (_plusPage) unawaited(_askTrial());
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _askTrial() async {
    final offers = await widget.plan.offers();
    if (!mounted) return;
    setState(() => _trial = offers.any((o) => o.trialDays > 0));
  }

  void _next() => unawaited(
    _pages.nextPage(
      duration: BoardMotion.settle,
      curve: BoardMotion.settleCurve,
    ),
  );

  Future<void> _seePlan() async {
    final active = await showPlusSheet(context, widget.plan);
    if (active && mounted) widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final metrics = BoardMetrics.of(context);
    final last = _page == _count - 1;
    final plan = widget.plan;
    const gap = BoardSpace.s;
    final List<Widget> buttons;
    if (last && _plusPage) {
      buttons = [
        BoardButton(
          key: const ValueKey('welcome:plan'),
          label: l.welcomeSeePlan,
          expand: true,
          onPressed: () => unawaited(_seePlan()),
        ),
        const SizedBox(height: gap),
        BoardButton(
          key: const ValueKey('welcome:free'),
          label: l.welcomeContinueFree,
          style: BoardButtonStyle.tinted,
          expand: true,
          onPressed: widget.onDone,
        ),
      ];
    } else if (last) {
      buttons = [
        BoardButton(
          key: const ValueKey('welcome:start'),
          label: l.welcomeStart,
          expand: true,
          onPressed: widget.onDone,
        ),
      ];
    } else {
      buttons = [
        BoardButton(
          key: const ValueKey('welcome:next'),
          label: l.welcomeNext,
          expand: true,
          onPressed: _next,
        ),
      ];
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: BoardSpace.s),
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: BoardButton(
              key: const ValueKey('welcome:skip'),
              label: l.welcomeSkip,
              style: BoardButtonStyle.plain,
              size: BoardButtonSize.medium,
              onPressed: widget.onDone,
            ),
          ),
        ),
        Expanded(
          child: PageView(
            key: const ValueKey('welcome:pages'),
            controller: _pages,
            onPageChanged: (i) => setState(() => _page = i),
            children: [
              const WelcomeToolsPage(),
              const WelcomeYoursPage(),
              if (_plusPage)
                WelcomePlusPage(
                  title: _trial == true
                      ? l.welcomePlusTitleTrial(AppBrand.plusName)
                      : l.welcomePlusTitle(AppBrand.plusName),
                  includesAi: plan.includesAi,
                  includesCloud: plan.includesCloud,
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: BoardSpace.m),
          child: _Dots(count: _count, current: _page),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            BoardSpace.l,
            0,
            BoardSpace.l,
            BoardSpace.l,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: welcomeMaxWidth),
              child: SizedBox(
                height: _plusPage
                    ? 2 * metrics.prominent + gap
                    : metrics.prominent,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: buttons,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final t = BoardTheme.of(context);
    return Semantics(
      label: AppL10n.of(context).welcomePageOf(current + 1, count),
      child: Row(
        key: const ValueKey('welcome:dots'),
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: AnimatedContainer(
                duration: BoardMotion.pressOut,
                width: i == current ? 18 : 7,
                height: 7,
                decoration: ShapeDecoration(
                  color: i == current ? t.accent : t.fillStrong,
                  shape: const StadiumBorder(),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
