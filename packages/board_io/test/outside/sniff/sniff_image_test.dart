import 'dart:typed_data';

import 'package:board_io/src/outside/sniff/sniff_image.dart';
import 'package:board_io/src/outside/sniff/sniffed_image.dart';
import 'package:test/test.dart';

import '../support.dart';

void main() {
  group('PNG', () {
    test('size from IHDR, no density', () {
      final s = sniffImage(png(640, 480))!;
      expect(s.type, ImageType.png);
      expect((s.width, s.height), (640, 480));
      expect((s.dpiX, s.dpiY), (null, null));
      expect(s.naturalSize, (w: 640.0, h: 480.0));
    });

    test('a 144-dpi screenshot lands at half its pixel size', () {
      final s = sniffImage(png(800, 600, ppm: 5669))!;
      expect(s.dpiX, closeTo(144, 0.01));
      expect(s.densityScale, 2);
      expect(s.naturalSize, (w: 400.0, h: 300.0));
    });

    test('72 and 96 dpi keep one pixel per unit', () {
      for (final dpi in [72.0, 96.0, 300.0]) {
        expect(sniffImage(png(800, 600, dpi: dpi))!.densityScale, 1);
      }
    });

    test('only 140–150 dpi halves, at both ends of the window', () {
      double scale(double dpi) =>
          sniffImage(png(100, 100, ppm: (dpi / 0.0254).ceil()))!.densityScale;
      double scaleFloor(double dpi) =>
          sniffImage(png(100, 100, ppm: (dpi / 0.0254).floor()))!.densityScale;
      expect(scale(140), 2);
      expect(scaleFloor(150), 2);
      expect(scaleFloor(140), 1);
      expect(scale(150), 1);
      expect(scale(110), 1);
      expect(scale(192), 1);
    });

    test('a pHYs without a unit states no density', () {
      final s = sniffImage(png(800, 600, ppm: 5669, unit: 0))!;
      expect(s.dpiX, isNull);
      expect(s.densityScale, 1);
    });

    test('pHYs after other chunks is found; after IDAT it is not read', () {
      final early = png(
        10,
        10,
        extra: [
          pngChunk('tEXt', 'Comment\x00hi'.codeUnits),
          pngChunk('pHYs', [0, 0, 22, 37, 0, 0, 22, 37, 1]),
        ],
      );
      expect(sniffImage(early)!.densityScale, 2);
      final b = png(10, 10);
      final idatEnd = b.length - 12;
      final late = Uint8List.fromList([
        ...b.sublist(0, idatEnd),
        ...pngChunk('pHYs', [0, 0, 22, 37, 0, 0, 22, 37, 1]),
        ...b.sublist(idatEnd),
      ]);
      expect(sniffImage(late)!.densityScale, 1);
    });

    test('truncated inside IHDR, empty, or impossible sizes are null', () {
      final b = png(10, 10);
      for (var cut = 0; cut < 33; cut++) {
        expect(sniffImage(b.sublist(0, cut)), isNull, reason: 'cut $cut');
      }
      expect(sniffImage(png(0, 10)), isNull);
      expect(sniffImage(png(10, 0)), isNull);
      expect(sniffImage(png(0x80000000, 10)), isNull);
    });

    test('a chunk whose length runs past the end stops the walk', () {
      final b = png(
        10,
        10,
        extra: [
          [0x7F, 0xFF, 0xFF, 0xFF, ...'tEXt'.codeUnits],
        ],
      );
      final s = sniffImage(b)!;
      expect((s.width, s.height), (10, 10));
    });
  });

  group('JPEG', () {
    test('SOF0, SOF1 and SOF2 behind several APPn segments', () {
      for (final sof in [0xC0, 0xC1, 0xC2]) {
        final s = sniffImage(
          jpeg(
            1024,
            768,
            sof: sof,
            segments: [
              jfif(),
              jpegSegment(0xE2, List<int>.filled(300, 7)),
              jpegSegment(0xED, List<int>.filled(40, 1)),
              jpegSegment(0xFE, 'a comment'.codeUnits),
              jpegSegment(0xDB, List<int>.filled(65, 0)),
            ],
          ),
        )!;
        expect(s.type, ImageType.jpeg);
        expect((s.width, s.height), (1024, 768), reason: 'SOF $sof');
      }
    });

    test('JFIF density in dots per inch and per centimetre', () {
      final inch = sniffImage(jpeg(10, 10, segments: [jfif(x: 144, y: 144)]))!;
      expect((inch.dpiX, inch.dpiY), (144.0, 144.0));
      expect(inch.densityScale, 2);
      final cm = sniffImage(
        jpeg(10, 10, segments: [jfif(unit: 2, x: 57, y: 57)]),
      )!;
      expect(cm.dpiX, closeTo(144.78, 0.01));
      final aspect = sniffImage(
        jpeg(10, 10, segments: [jfif(unit: 0, x: 1, y: 1)]),
      )!;
      expect(aspect.dpiX, isNull);
    });

    test('EXIF orientation in both byte orders swaps sides for 5–8', () {
      for (final big in [true, false]) {
        for (var o = 1; o <= 8; o++) {
          final s = sniffImage(
            jpeg(
              400,
              300,
              segments: [exif(bigEndian: big, orientation: o)],
            ),
          )!;
          expect(s.orientation, o, reason: 'big $big, orientation $o');
          expect(
            s.naturalSize,
            o >= 5 ? (w: 300.0, h: 400.0) : (w: 400.0, h: 300.0),
          );
        }
      }
    });

    test('EXIF resolution is a density; an invalid orientation reads 1', () {
      for (final big in [true, false]) {
        final s = sniffImage(
          jpeg(
            400,
            300,
            segments: [exif(bigEndian: big, orientation: 9, dpi: 144)],
          ),
        )!;
        expect(s.orientation, 1);
        expect(s.dpiX, 144);
        expect(s.densityScale, 2);
      }
    });

    test('JFIF density wins over EXIF', () {
      final s = sniffImage(
        jpeg(
          10,
          10,
          segments: [jfif(x: 72, y: 72), exif(bigEndian: true, dpi: 144)],
        ),
      )!;
      expect(s.dpiX, 72);
    });

    test('fill bytes before a marker are skipped', () {
      final b = jpeg(10, 20, segments: [jfif()]);
      final filled = Uint8List.fromList([
        0xFF,
        0xD8,
        0xFF,
        0xFF,
        ...b.sublist(2),
      ]);
      expect(sniffImage(filled)!.height, 20);
    });

    test('truncated anywhere before the frame header is null', () {
      final b = jpeg(
        10,
        20,
        segments: [jfif(), exif(bigEndian: false, orientation: 6)],
      );
      final frameEnd = b.length - 13;
      for (var cut = 0; cut < frameEnd; cut++) {
        expect(sniffImage(b.sublist(0, cut)), isNull, reason: 'cut $cut');
      }
      expect(sniffImage(b.sublist(0, frameEnd))!.orientation, 6);
    });

    test('scan or end before any frame, bad lengths, zero size are null', () {
      expect(sniffImage(Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xD9])), isNull);
      expect(
        sniffImage(
          Uint8List.fromList([
            0xFF,
            0xD8,
            ...jpegSegment(0xDA, [0]),
          ]),
        ),
        isNull,
      );
      expect(
        sniffImage(Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x01])),
        isNull,
      );
      expect(sniffImage(jpeg(0, 10)), isNull);
      expect(sniffImage(jpeg(10, 0)), isNull);
    });

    test('an EXIF pointer that leaves the segment is ignored', () {
      final seg = exif(bigEndian: true, orientation: 6);
      final hostile = [...seg];
      const ifdPointer = 4 + 6 + 4;
      hostile.setRange(ifdPointer, ifdPointer + 4, [0x7F, 0xFF, 0xFF, 0xF0]);
      final s = sniffImage(jpeg(10, 10, segments: [hostile]))!;
      expect(s.orientation, 1);
    });
  });

  group('GIF', () {
    test('87a and 89a', () {
      for (final v in ['87a', '89a']) {
        final s = sniffImage(gif(320, 200, version: v))!;
        expect(s.type, ImageType.gif);
        expect((s.width, s.height), (320, 200));
      }
    });

    test('truncated or empty is null', () {
      expect(sniffImage(gif(10, 10).sublist(0, 9)), isNull);
      expect(sniffImage(gif(0, 10)), isNull);
    });
  });

  group('WebP', () {
    test('VP8, VP8L and VP8X', () {
      expect(sniffImage(webpLossy(640, 480)), _sized(ImageType.webp, 640, 480));
      expect(
        sniffImage(webpLossless(16383, 1)),
        _sized(ImageType.webp, 16383, 1),
      );
      expect(
        sniffImage(webpExtended(70000, 3)),
        _sized(ImageType.webp, 70000, 3),
      );
    });

    test('truncated or with an unknown chunk is null', () {
      final b = webpLossy(10, 10);
      for (var cut = 0; cut < 30; cut++) {
        expect(sniffImage(b.sublist(0, cut)), isNull, reason: 'cut $cut');
      }
      final other = Uint8List.fromList(b)..setRange(12, 16, 'ALPH'.codeUnits);
      expect(sniffImage(other), isNull);
      final noStartCode = Uint8List.fromList(b)..[23] = 0;
      expect(sniffImage(noStartCode), isNull);
    });
  });

  group('recognised without a size', () {
    test('BMP, TIFF, HEIC and AVIF', () {
      final cases = {
        bmp(): ImageType.bmp,
        tiff(): ImageType.tiff,
        ftyp('heic', ['mif1', 'heic']): ImageType.heic,
        ftyp('mif1', ['heic']): ImageType.heic,
        ftyp('avif', ['avif', 'mif1']): ImageType.avif,
        ftyp('mif1', ['avif']): ImageType.avif,
      };
      cases.forEach((bytes, type) {
        final s = sniffImage(bytes)!;
        expect(s.type, type);
        expect(s.isSized, isFalse);
        expect(s.isStorable, isFalse);
        expect(s.naturalSize, isNull);
      });
    });

    test('an ftyp of another kind (MP4 video) is not an image', () {
      expect(sniffImage(ftyp('isom', ['iso2', 'mp41'])), isNull);
    });

    test('text that starts with "BM" is not a bitmap', () {
      expect(sniffImage(utf8Bytes('BMW sales report for 2026')), isNull);
    });
  });

  test('anything else is null, whatever it claims to be', () {
    expect(sniffImage(Uint8List(0)), isNull);
    expect(
      sniffImage(utf8Bytes('<svg xmlns="http://www.w3.org/2000/svg"/>')),
      isNull,
    );
    expect(sniffImage(utf8Bytes('%PDF-1.7')), isNull);
    expect(sniffImage(Uint8List.fromList([0x89, 0x50, 0x4E, 0x47])), isNull);
  });
}

Matcher _sized(ImageType type, int w, int h) => isA<SniffedImage>()
    .having((s) => s.type, 'type', type)
    .having((s) => s.width, 'width', w)
    .having((s) => s.height, 'height', h);
