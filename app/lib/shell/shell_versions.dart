part of 'shell_controller.dart';

extension VersionActions on ShellController {
  bool keepsVersions(DocumentSession session) =>
      session.source is LibrarySource;

  Future<void> showVersionsOf(DocumentSession session) async {
    if (!keepsVersions(session)) return;
    if (session.isDirty) await session.save();
    await showVersions?.call(session);
  }

  Future<bool> restoreVersion(
    DocumentSession session,
    DocumentVersion version,
  ) async {
    final source = session.source;
    if (source is! LibrarySource) return false;
    try {
      session.controller.commitTextEdit();
      if (await session.save()) {
        final file = await services.library.readVersion(source.id, version.at);
        if (file != null && !session.isClosed) {
          await services.library.keepVersion(source.id);
          session.becomeAs(file);
          await session.save(withPreview: true);
          return true;
        }
      }
    } on Object {}
    notify(const VersionFailedNotice());
    return false;
  }

  Future<DocumentSession?> openVersionAsCopy(
    DocumentSession session,
    DocumentVersion version,
  ) async {
    final source = session.source;
    if (source is! LibrarySource) return null;
    final library = services.library;
    try {
      final file = await library.readVersion(source.id, version.at);
      if (file != null) {
        final doc = file.document;
        final title = (doc.root.title ?? '').trim();
        doc.apply(
          Transaction([
            UpdateOp(NodeId.root, {
              K.title: _l.copyOf(title.isEmpty ? _l.untitled : title),
            }),
          ], label: 'Rename'),
        );
        return _add(
          doc,
          LibrarySource(
            library,
            library.newId(),
            fileUnder: library.entry(source.id)?.subject,
          ),
          assets: session.assetsFor(file),
          needsSave: true,
        );
      }
    } on Object {}
    notify(const VersionFailedNotice());
    return null;
  }
}
