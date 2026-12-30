library;

import 'package:board_core/board_core.dart';
import 'package:board_io/board_io.dart';

import 'harness.dart';

void editOutside(Harness h, String path, List<Op> Function(Document) ops) {
  final file = BoardCodec.decode(h.file(path).readAsBytesSync());
  file.document.apply(Transaction(ops(file.document)));
  h
      .file(path)
      .writeAsBytesSync(
        BoardCodec.encode(
          file.document,
          modifiedAt: DateTime.utc(2026, 2),
          basedOn: file.manifest,
        ),
      );
}
