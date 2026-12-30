library;

import 'package:board_editor/board_editor.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

class EditorBuilder extends StatefulWidget {
  const EditorBuilder({
    super.key,
    required this.controller,
    required this.flags,
    required this.builder,
    this.child,
  });

  final EditorController controller;

  final EditorChange flags;

  final Widget Function(
    BuildContext context,
    EditorController controller,
    Widget? child,
  )
  builder;

  final Widget? child;

  @override
  State<EditorBuilder> createState() => _EditorBuilderState();
}

class _EditorBuilderState extends State<EditorBuilder> {
  void Function()? _unlisten;
  bool _deferred = false;

  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  @override
  void didUpdateWidget(EditorBuilder old) {
    super.didUpdateWidget(old);
    if (!identical(old.controller, widget.controller)) {
      _unlisten?.call();
      _subscribe();
    }
  }

  void _subscribe() {
    _unlisten = widget.controller.changes.listen(_onChange);
  }

  void _onChange(EditorChange change) {
    if (!change.has(widget.flags) || !mounted) return;
    final phase = SchedulerBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.persistentCallbacks) {
      if (_deferred) return;
      _deferred = true;
      SchedulerBinding.instance.addPostFrameCallback((_) {
        _deferred = false;
        if (mounted) setState(() {});
      });
      return;
    }
    setState(() {});
  }

  @override
  void dispose() {
    _unlisten?.call();
    _unlisten = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, widget.controller, widget.child);
}

class EditorValue<T> extends StatefulWidget {
  const EditorValue({
    super.key,
    required this.controller,
    required this.read,
    required this.builder,
  });

  final EditorController controller;

  final T Function(EditorController controller) read;

  final Widget Function(BuildContext context, T value) builder;

  @override
  State<EditorValue<T>> createState() => _EditorValueState<T>();
}

class _EditorValueState<T> extends State<EditorValue<T>> {
  void Function()? _unlisten;
  late T _value;

  @override
  void initState() {
    super.initState();
    _unlisten = widget.controller.changes.listen(_onChange);
  }

  @override
  void didUpdateWidget(EditorValue<T> old) {
    super.didUpdateWidget(old);
    if (!identical(old.controller, widget.controller)) {
      _unlisten?.call();
      _unlisten = widget.controller.changes.listen(_onChange);
    }
  }

  void _onChange(EditorChange change) {
    if (!change.has(
      EditorChange.page | EditorChange.document | EditorChange.settings,
    )) {
      return;
    }
    if (!mounted || widget.read(widget.controller) == _value) return;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    } else {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _unlisten?.call();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _value = widget.read(widget.controller));
}
