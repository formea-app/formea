import 'package:board_core/board_core.dart';
import 'package:test/test.dart';

void main() {
  const a = PageRecording(asset: 'aa', durationMs: 1500, startedAtMs: 10);
  const b = PageRecording(asset: 'bb', durationMs: 20, startedAtMs: 30);

  test('reads the stored list and skips what it does not understand', () {
    final stored = [
      a.toJson(),
      'noise',
      {'asset': 7},
      {'asset': 'cc', 'ms': -4, 'at': 'soon', 'mood': 'calm'},
    ];
    expect(PageRecording.listOf(stored), [
      a,
      const PageRecording(asset: 'cc', durationMs: 0, startedAtMs: 0),
    ]);
    expect(PageRecording.listOf(null), isEmpty);
    expect(PageRecording.listOf('x'), isEmpty);
  });

  test('adding appends once and keeps unknown entries', () {
    final stored = [
      {'future': true},
      a.toJson(),
    ];
    final next = PageRecording.withAdded(stored, b)!;
    expect(next, [
      {'future': true},
      a.toJson(),
      b.toJson(),
    ]);
    expect(PageRecording.withAdded(next, b), isNull);
    expect(PageRecording.withAdded(null, a), [a.toJson()]);
  });

  test('removing drops the entry; the last one clears the key', () {
    final stored = [
      a.toJson(),
      {'future': true},
      b.toJson(),
    ];
    expect(PageRecording.withRemoved(stored, 'aa'), [
      {'future': true},
      b.toJson(),
    ]);
    expect(identical(PageRecording.withRemoved(stored, 'zz'), stored), isTrue);
    expect(PageRecording.withRemoved([a.toJson()], 'aa'), isNull);
  });

  test('a page exposes its recordings', () {
    final doc = Document.blank();
    final page = doc.pages.first;
    expect(page.recordings, isEmpty);
    doc.apply(
      Transaction([
        UpdateOp(page.id, {
          K.recordings: [a.toJson(), b.toJson()],
        }),
      ]),
    );
    expect(doc.pages.first.recordings, [a, b]);
  });
}
