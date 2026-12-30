part of 'shell_controller.dart';

abstract interface class NotebookPrompts {
  Future<NotebookSetup?> askNotebookSetup(NotebookSetup initial);
}

extension NotebookFlows on ShellController {
  Document _blank(BoardProfile profile, {String? paper}) =>
      profile == BoardProfile.notebook
      ? notebookDocument(
          paper: paper,
          pageName: _l.defaultPageName,
          layerName: _l.defaultLayerName,
        )
      : Document.blank(
          profile: profile,
          pageName: _l.defaultPageName,
          layerName: _l.defaultLayerName,
        );

  String get datedTitle => _l.quickPageTitle(services.env.clock.now());

  NotebookSetup newNotebookSetup() {
    final subject = services.library.subject(homeSubject.value);
    final setup = NotebookSetup.defaults(title: subject?.name ?? datedTitle);
    return subject == null ? setup : setup.copyWith(coverColor: subject.color);
  }

  Future<DocumentSession?> newNotebook() async {
    final p = prompts;
    if (p is! NotebookPrompts) return null;
    final s = await (p as NotebookPrompts).askNotebookSetup(newNotebookSetup());
    if (s == null) return null;
    final title = s.title.trim();
    final session = _openNotebook(
      notebookDocument(
        title: title.isEmpty ? datedTitle : title,
        size: s.paperSize,
        paper: s.paperTemplate,
        plainPaper: s.paperTemplate == null,
        background: s.paperColor,
        cover: s.cover,
        coverColor: s.coverColor,
        pageName: _l.defaultPageName,
        layerName: _l.defaultLayerName,
      ),
      needsSave: true,
    );
    await save(session);
    return session;
  }

  String _freshDatedTitle() {
    final base = datedTitle;
    final taken = {for (final e in services.library.documents) e.title};
    if (!taken.contains(base)) return base;
    var n = 2;
    while (taken.contains(_l.quickPageTitleNumbered(base, n))) {
      n++;
    }
    return _l.quickPageTitleNumbered(base, n);
  }

  DocumentSession quickPage() => _openNotebook(
    notebookDocument(
      title: _freshDatedTitle(),
      pageName: _l.defaultPageName,
      layerName: _l.defaultLayerName,
    ),
  );

  DocumentSession _openNotebook(Document document, {bool needsSave = false}) {
    final library = services.library;
    return _add(
      document,
      LibrarySource(library, library.newId()),
      needsSave: needsSave,
    );
  }
}
