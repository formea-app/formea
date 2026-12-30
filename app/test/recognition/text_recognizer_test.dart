import 'package:board_app/recognition/text_recognizer.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

RecognizedLine _line(String text, double left, double top) =>
    RecognizedLine(text: text, left: left, top: top, width: 0.3, height: 0.04);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a line is parsed from a map; junk and blank text are not lines', () {
    final l = RecognizedLine.tryParse(const {
      'text': '  Tarea  ',
      'x': 0.1,
      'y': 0.2,
      'w': 0.5,
      'h': 0.05,
      'confidence': 0.5,
    })!;
    expect(l.text, 'Tarea');
    expect([l.left, l.top, l.width, l.height], [0.1, 0.2, 0.5, 0.05]);
    expect(l.confidence, 0.5);
    expect(RecognizedLine.tryParse('x'), isNull);
    expect(RecognizedLine.tryParse(const {'text': '   '}), isNull);
    expect(RecognizedLine.tryParse(const {'x': 1}), isNull);
    final bare = RecognizedLine.tryParse(const {'text': 'a', 'x': 'no'})!;
    expect([bare.left, bare.confidence], [0, 1]);
  });

  test('lines read top to bottom, and left to right on one row', () {
    expect(
      readingOrderText([
        _line('third', 0.1, 0.50),
        _line('right', 0.6, 0.11),
        _line('first', 0.1, 0.10),
        _line('second', 0.1, 0.30),
      ]),
      'first  right\nsecond\nthird',
    );
    expect(readingOrderText(const []), '');
  });

  group('the channel', () {
    const channel = MethodChannel('board/text_recognition');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    tearDown(() => messenger.setMockMethodCallHandler(channel, null));

    test('sends the picture and the languages, and parses the lines', () async {
      MethodCall? seen;
      messenger.setMockMethodCallHandler(channel, (call) async {
        seen = call;
        return [
          {'text': 'PV = nRT', 'x': 0.1, 'y': 0.2, 'w': 0.3, 'h': 0.05},
          'junk',
        ];
      });
      final lines = await const ChannelTextRecognizer().recognize(
        Uint8List.fromList(const [1, 2, 3]),
        languages: const ['es', 'en'],
      );
      expect(seen!.method, 'recognize');
      final args = seen!.arguments as Map<Object?, Object?>;
      expect(args['png'], [1, 2, 3]);
      expect(args['languages'], ['es', 'en']);
      expect(lines!.single.text, 'PV = nRT');
    });

    test(
      'a platform error, or no platform side, is "could not read"',
      () async {
        messenger.setMockMethodCallHandler(channel, (call) async {
          throw PlatformException(code: 'unreadable');
        });
        const reader = ChannelTextRecognizer();
        expect(await reader.recognize(Uint8List(0)), isNull);
        messenger.setMockMethodCallHandler(channel, null);
        expect(await reader.recognize(Uint8List(0)), isNull);
      },
    );
  });

  test('without a reader the feature is off', () async {
    const none = NoTextRecognizer();
    expect(none.isAvailable, isFalse);
    expect(await none.recognize(Uint8List(0)), isNull);
  });
}
