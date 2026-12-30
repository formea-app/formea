library;

import 'dart:async';

import 'package:board_ui/board_ui.dart';
import 'package:flutter/material.dart';

import '../app/app_services.dart';
import 'welcome_flow.dart';

class WelcomeHost extends StatefulWidget {
  const WelcomeHost({super.key, required this.services, required this.child});

  final AppServices services;

  final Widget child;

  @override
  State<WelcomeHost> createState() => _WelcomeHostState();
}

class _WelcomeHostState extends State<WelcomeHost> {
  late final bool _hosts;

  late bool _open;

  bool? _asDialog;
  bool _dialogRequested = false;

  @override
  void initState() {
    super.initState();
    final services = widget.services;
    _hosts = services.welcome.shouldShow(services.settings.value);
    _open = _hosts;
    if (_hosts) services.welcome.shownThisRun = true;
  }

  void _finish() {
    if (!_open) return;
    if (mounted) setState(() => _open = false);
    unawaited(
      widget.services.settings.update((s) => s.copyWith(welcomeSeen: true)),
    );
  }

  Future<void> _showDialog() async {
    if (!mounted) return;
    await showBoardSheet<void>(
      context: context,
      presentation: BoardSheetPresentation.dialog,
      builder: (c) => WelcomeFlow(
        plan: widget.services.plan,
        onDone: () => closeRouteOf(c),
      ),
    );
    _finish();
  }

  @override
  Widget build(BuildContext context) {
    if (!_hosts) return widget.child;
    final asDialog = _asDialog ??=
        !BoardDensity.of(context).isTouch ||
        MediaQuery.sizeOf(context).width >= BoardLayout.mediumMin;
    if (asDialog && _open && !_dialogRequested) {
      _dialogRequested = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _showDialog());
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (!asDialog)
          AnimatedSwitcher(
            duration: BoardMotion.pressOut,
            child: _open
                ? _WelcomeScreen(
                    key: const ValueKey('welcome:screen'),
                    child: WelcomeFlow(
                      plan: widget.services.plan,
                      onDone: _finish,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
      ],
    );
  }
}

class _WelcomeScreen extends StatelessWidget {
  const _WelcomeScreen({super.key, required this.child});

  final WelcomeFlow child;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) child.onDone();
    },
    child: ColoredBox(
      color: BoardTheme.of(context).chromeAlt,
      child: SafeArea(child: child),
    ),
  );
}
