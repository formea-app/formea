part of 'shell_controller.dart';

const Duration presentingSurvives = Duration(minutes: 10);

const Set<String> _whilePresenting = {
  ShellCommand.present,
  ShellCommand.save,
  ShellCommand.close,
  ShellCommand.home,
  ShellCommand.showDocument,
};

final class _Presentation {
  _Presentation(this.session)
    : tool = session.controller.toolId,
      args = session.controller.toolArgs,
      selection = session.controller.selection.ids.toList(),
      ink = session.controller.settings.ink,
      page = session.controller.pageId,
      camera = session.controller.camera,
      insets = session.controller.stripInsets,
      _without = Document.fromNodes(session.controller.document.allNodes) {
    _stopFollowing = session.controller.document.changes.listen((change) {
      if (change.transaction.origin == TxOrigin.remote) {
        _without.apply(change.transaction);
      }
    });
  }

  final DocumentSession session;
  final String tool;
  final Map<String, Object?> args;
  final List<NodeId> selection;
  final InkMemory ink;
  final NodeId page;
  final Camera camera;
  final StripInsets insets;
  late final void Function() stopWatching;

  final Document _without;
  late final void Function() _stopFollowing;

  bool asking = false;

  List<Op> get discarding =>
      opsBetween(session.controller.document, _without, keep: const {K.title});

  void stop() {
    stopWatching();
    _stopFollowing();
  }

  void restoreView() {
    final c = session.controller;
    if (session.isClosed || c.pageId != page) return;
    c
      ..stripInsets = insets
      ..camera = camera;
  }

  void restore() {
    if (session.isClosed) return;
    final c = session.controller..offersNewSheet = true;
    var pens = ink;
    for (final m in c.settings.ink.mixed.reversed) {
      if (!ink.mixed.contains(m)) pens = pens.mixing(m);
    }
    c
      ..updateSettings((s) => s.copyWith(ink: pens))
      ..setTool(tool, args: args)
      ..select([
        for (final id in selection)
          if (c.document.node(id) != null) id,
      ]);
    restoreView();
  }
}

extension Presenting on ShellController {
  bool get isPresenting => _presenting != null;

  bool mayRun(String id) => !isPresenting || _whilePresenting.contains(id);

  void present(DocumentSession session) {
    if (session.isClosed || !_sessions.contains(session)) return;
    if (_presenting?.session == session) return;
    activate(session);
    final c = session.controller..commitTextEdit();
    final now = _Presentation(session);
    c
      ..clearSelection()
      ..offersNewSheet = false
      ..setTool('pen');
    now.stopWatching = c.changes.listen((change) {
      if (!change.has(EditorChange.tool | EditorChange.selection)) return;
      scheduleMicrotask(() {
        if (_presenting != now || session.isClosed) return;
        if (c.selection.isNotEmpty) c.clearSelection();
        if (!_presentTools.contains(c.toolId)) c.setTool('hand');
      });
    });
    _presenting = now;
    _changed();
  }

  Future<void> leavePresenting() async {
    final now = _presenting;
    if (now == null || now.asking) return;
    now.session.controller.commitTextEdit();
    if (askKeepPresented case final ask? when now.discarding.isNotEmpty) {
      now.asking = true;
      final keep = await ask(versions: keepsVersions(now.session));
      now.asking = false;
      if (_presenting != now || keep == null) return;
      if (!keep) await _discardPresented(now);
      if (_presenting != now) return;
    }
    stopPresenting();
  }

  Future<void> _discardPresented(_Presentation now) async {
    final session = now.session;
    final source = session.source;
    void discard() => session.controller.apply(
      now.discarding,
      label: 'Discard what was written',
    );
    if (source is! LibrarySource) return discard();
    try {
      if (await session.save()) {
        await services.library.keepVersion(source.id);
        if (session.isClosed) return;
        discard();
        await session.save(withPreview: true);
        return;
      }
    } on Object {}
    notify(const VersionFailedNotice());
  }

  void stopPresenting() {
    final was = _presenting;
    if (was == null) return;
    _presenting = null;
    was
      ..stop()
      ..restore();
    _changed();
    afterLayout(() {
      if (_presenting == null && _active == was.session) was.restoreView();
    });
  }

  static const Set<String> _presentTools = {
    'hand',
    'pen',
    'eraser',
    PointerTool.toolId,
  };
}
