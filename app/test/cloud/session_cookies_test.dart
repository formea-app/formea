import 'package:board_app/cloud/session_cookies.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 12, 12);

  test('splits joined headers, not the comma of a date', () {
    final cookies = parseSetCookie(
      'a=1; Expires=Wed, 21 Oct 2099 07:28:00 GMT; Path=/,b=2; HttpOnly',
      now: now,
    );
    expect(
      [for (final c in cookies) (c.name, c.value, c.expired)],
      [('a', '1', false), ('b', '2', false)],
    );
  });

  test('a cookie the server expires is removed from the jar', () {
    var jar = applySetCookie(const {}, 'a=1, b=2', now: now);
    expect(jar, {'a': '1', 'b': '2'});
    jar = applySetCookie(jar, 'a=; Max-Age=0', now: now);
    expect(jar, {'b': '2'});
    jar = applySetCookie(
      jar,
      'b=3; Expires=Thu, 01 Jan 1970 00:00:00 GMT',
      now: now,
    );
    expect(jar, isEmpty);
    expect(cookieHeader(jar), isNull);
    expect(cookieHeader({'x': '1', 'y': '2'}), 'x=1; y=2');
  });
}
