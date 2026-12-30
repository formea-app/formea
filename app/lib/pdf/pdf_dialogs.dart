library;

import '../platform/file_dialogs.dart';

abstract interface class PdfDialogs {
  Future<PickedFile?> openPdf();
}
