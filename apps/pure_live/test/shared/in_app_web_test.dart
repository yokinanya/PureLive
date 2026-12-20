import 'package:flutter_test/flutter_test.dart';
import 'package:live_net/live_net.dart';
import 'package:pure_live/shared/in_app_web.dart';

void main() {
  test('Cookie headers keep values containing equals and ignore empty pairs', () {
    expect(parseCookieHeader(' sessionid=a=b ; empty= ; ; ttwid=token '), [
      (name: 'sessionid', value: 'a=b'),
      (name: 'ttwid', value: 'token'),
    ]);
  });

  test('saved web-search cookies are written to the site domain before navigation', () async {
    final writes = <({Uri url, String name, String value, String domain})>[];
    final page = Uri.parse('https://www.douyin.com/search/tester?type=live');

    await primeWebCookies(
      page,
      'sessionid=sessionid=abc; ttwid=token; signed=a=b',
      writer: ({required url, required name, required value, required domain}) async {
        writes.add((url: url, name: name, value: value, domain: domain));
      },
    );

    expect(writes.map((cookie) => (cookie.name, cookie.value, cookie.domain)), [
      ('sessionid', 'sessionid=abc', '.douyin.com'),
      ('ttwid', 'token', '.douyin.com'),
      ('signed', 'a=b', '.douyin.com'),
    ]);
    expect(writes.every((cookie) => cookie.url == page), isTrue);
  });

  test('only a saved login is primed; signed-out web search writes nothing', () async {
    final vault = MemoryCookieVault();
    addTearDown(vault.dispose);
    final writes = <String>[];
    final page = Uri.parse('https://www.twitch.tv/search?term=tester');
    Future<void> write({required Uri url, required String name, required String value, required String domain}) async {
      writes.add('$name@$domain');
    }

    await primeSavedWebCookies(vault, platform: 'twitch', page: page, writer: write);
    expect(writes, isEmpty);
    vault.set('twitch', 'auth-token=fixture; login=tester');
    await primeSavedWebCookies(vault, platform: 'twitch', page: page, writer: write);
    expect(writes, ['auth-token@.twitch.tv', 'login@.twitch.tv']);
  });

  test('a non-empty malformed Cookie header fails visibly and writes nothing', () async {
    final writes = <String>[];
    await expectLater(
      primeWebCookies(
        Uri.parse('https://www.douyin.com/search/tester?type=live'),
        'not-a-cookie',
        writer: ({required url, required name, required value, required domain}) async {
          writes.add(name);
        },
      ),
      throwsFormatException,
    );
    expect(writes, isEmpty);
  });
}
