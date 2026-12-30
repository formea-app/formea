import 'dart:io';
import 'dart:typed_data';

import 'package:board_app/app/app_services.dart';
import 'package:board_app/platform/file_dialogs.dart';
import 'package:board_app/session/clock.dart';
import 'package:board_app/session/renderer.dart';
import 'package:board_app/shell/shell_controller.dart';
import 'package:board_app/video/video_encoder.dart';
import 'package:board_app/video/video_export.dart';
import 'package:board_app/video/video_options.dart';
import 'package:board_core/board_core.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/date_symbol_data_local.dart';

bool hasBox(Uint8List bytes, String name) {
  final c = name.codeUnits;
  for (var i = 0; i + 3 < bytes.length; i++) {
    if (bytes[i] == c[0] &&
        bytes[i + 1] == c[1] &&
        bytes[i + 2] == c[2] &&
        bytes[i + 3] == c[3]) {
      return true;
    }
  }
  return false;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  for (final board in [VideoBoard.whiteboard, VideoBoard.chalkboard]) {
    testWidgets('a ${board.name} video becomes a playable MP4', (tester) async {
      BoardFonts.registerLicenses();
      await tester.runAsync(BoardFonts.load);
      await initializeDateFormatting();
      final make = platformVideoEncoder();
      expect(make, isNotNull, reason: 'no encoder on this platform');
      final services = await AppServices.memory(
        clock: const SystemClock(),
        renderer: FlutterDocumentRenderer(),
        dialogs: FileSelectorDialogs(null),
      );
      final shell = ShellController(services);
      addTearDown(shell.dispose);
      final s = shell.quickPage();
      final c = s.controller;
      final paper = (c.document.node(c.pageId)! as PageNode).paperRect!;
      const lines = [
        'Arquitectura de una app',
        'App -> API -> Base de datos',
        'La IA dibuja el diagrama',
      ];
      for (final (i, line) in lines.indexed) {
        c
          ..createTextAt(Vec2(paper.left + 60, paper.top + 120 + i * 90))
          ..updateTextEdit(RichText.plain(line))
          ..commitTextEdit();
      }

      final video = revealVideoOf(
        s,
        VideoChoices(board: board, length: VideoLength.s15),
        (hd: false, watermark: 'Formea', endCard: 'Formea'),
      );
      final path =
          '${Directory.systemTemp.path}/formea-video-${board.name}.mp4';
      final job = VideoExportJob(
        frames: RevealFrameSource(video),
        encoder: make!(),
        path: path,
        seconds: video.duration,
      );
      addTearDown(job.dispose);
      final started = DateTime.now();
      final outcome = await tester.runAsync(job.run);
      final took = DateTime.now().difference(started);
      expect(outcome, VideoExportOutcome.done);

      final file = File(path);
      expect(file.existsSync(), isTrue);
      final bytes = file.readAsBytesSync();
      // ignore: avoid_print
      print(
        'VIDEO ${board.name} $path ${bytes.length} bytes, '
        '${job.frameCount} frames in ${took.inMilliseconds} ms',
      );
      expect(bytes.length, greaterThan(20 * 1024));
      expect(String.fromCharCodes(bytes.sublist(4, 8)), 'ftyp');
      expect(hasBox(bytes, 'moov'), isTrue, reason: 'no index: not playable');
      expect(hasBox(bytes, 'avc1'), isTrue, reason: 'not H.264');
    });
  }
}
