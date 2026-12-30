import 'dart:typed_data';

import 'package:board_io/src/outside/outside_content.dart';
import 'package:board_io/src/outside/outside_notice.dart';
import 'package:test/test.dart';

OutsideItem _file(String name) =>
    OutsideItem(forms: {'x/y': Uint8List(0)}, fileName: name);

void main() {
  test('file name parts', () {
    expect(_file('photo.PNG').extension, 'png');
    expect(_file('photo.PNG').baseName, 'photo');
    expect(_file(r'C:\shots\a.b.jpeg').baseName, 'a.b');
    expect(_file('/home/x.y/README').extension, isNull);
    expect(_file('/home/x.y/README').baseName, 'README');
    expect(_file('.png').baseName, '.png');
    expect(_file('.png').extension, isNull);
    expect(_file('trailing.').extension, isNull);
    expect(OutsideItem(forms: const {}).baseName, isNull);
  });

  test('forms are found without case or parameters', () {
    final item = OutsideItem(
      forms: {' TEXT/HTML ;charset=utf-8': Uint8List(1)},
    );
    expect(item.has('text/html'), isTrue);
    expect(item.form('text/plain'), isNull);
  });

  test('notices aggregate by kind and detail in first-seen order', () {
    final sink = NoticeSink()
      ..add(OutsideNoticeKind.unsupported, detail: 'a.pdf')
      ..add(OutsideNoticeKind.tooManyPictures)
      ..add(OutsideNoticeKind.unsupported, detail: 'a.pdf')
      ..add(OutsideNoticeKind.unsupported, detail: 'b.pdf');
    expect(sink.toList(), const [
      OutsideNotice(
        kind: OutsideNoticeKind.unsupported,
        detail: 'a.pdf',
        count: 2,
      ),
      OutsideNotice(kind: OutsideNoticeKind.tooManyPictures),
      OutsideNotice(kind: OutsideNoticeKind.unsupported, detail: 'b.pdf'),
    ]);
    expect(sink.total, 4);
    expect(sink.toList().first.message, 'unsupported (a.pdf) ×2');
  });
}
