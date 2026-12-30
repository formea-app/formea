part of 'shell_controller.dart';

extension SheetInsertion on ShellController {
  bool canInsertSheets(DocumentSession session) {
    final c = session.controller;
    return !session.isClosed &&
        (c.strip != null || c.profile.id == BoardProfile.notebook);
  }

  Future<void> insertPdfPages(DocumentSession session) async {
    final dialogs = services.dialogs;
    if (dialogs is! PdfDialogs) return;
    final picked = await (dialogs as PdfDialogs).openPdf();
    if (picked == null) return;
    final FileSheets file;
    try {
      file = await pdfFileSheets(
        picked.bytes,
        engine: services.env.pdfEngine,
        name: picked.name,
      );
    } on PdfOpenException catch (e) {
      notify(PdfImportFailedNotice(e.problem, picked.name));
      return;
    }
    _insertSheets(session, [file]);
  }

  Future<void> insertPicturePages(DocumentSession session) async {
    final picked = await services.dialogs.openImages();
    if (picked.isEmpty) return;
    final width = _sheetWidth(session.controller);
    final files = <FileSheets>[];
    var unreadable = 0;
    for (final p in picked) {
      final file = await pictureFileSheets(
        p.bytes,
        normalizer: services.env.normalizer,
        width: width,
        name: p.name,
      );
      file == null ? unreadable++ : files.add(file);
    }
    _insertSheets(session, files);
    if (unreadable > 0) {
      notify(
        OutsideNoticesNotice([
          OutsideNotice(
            kind: OutsideNoticeKind.unreadableImage,
            count: unreadable,
          ),
        ]),
      );
    }
  }

  void _insertSheets(DocumentSession session, List<FileSheets> files) {
    if (files.isEmpty || !canInsertSheets(session)) return;
    final c = session.controller;
    if (c.textEdit != null) c.commitTextEdit();
    for (final f in files) {
      session.assets.put(f.asset);
    }
    insertSheets(c, [for (final f in files) ...f.sheets]);
  }

  static double _sheetWidth(EditorController c) =>
      switch (c.document.node(c.pageId)) {
        PageNode(paperSize: final size?) => size.x,
        _ => defaultNotebookPaperSize.x,
      };
}
