import 'dart:convert';
import 'dart:io';

import 'package:ap_common_core/injector.dart';
import 'package:ap_common_flutter_ui/ap_common_flutter_ui.dart';
import 'package:ap_common_flutter_ui/src/utils/release_notes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

class _NotesBundle extends CachingAssetBundle {
  _NotesBundle(this.json);
  final String json;

  @override
  Future<ByteData> load(String key) async {
    if (key != 'changelog.json') throw FlutterError('Missing $key');
    return ByteData.sublistView(utf8.encode(json));
  }
}

class _Platform extends Fake implements PlatformUtil {
  String? url;

  @override
  Future<void> launchUrl(String url) async => this.url = url;
}

void main() {
  const int build = 20106;
  const String bundled =
      '{"20106":{"version":"2.1.1","zh-TW":"本機說明","en-US":"Bundled notes"}}';
  const String online =
      '{"20106":{"version":"2.1.1","zh-TW":["修正公車","改善提示"],"en-US":"Fix bus"}}';

  Future<ReleaseNotes?> resolve({
    String body = online,
    String mime = 'text/plain; charset=utf-8',
    int status = 200,
    String locale = 'zh-TW',
    bool offline = false,
  }) async {
    final Dio dio = Dio();
    addTearDown(() => dio.close(force: true));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
          if (offline) {
            handler.reject(
              DioException.connectionError(
                requestOptions: options,
                reason: 'Failed host lookup',
                error: const SocketException('Failed host lookup'),
              ),
            );
          } else {
            handler.resolve(
              Response<String>(
                requestOptions: options,
                statusCode: status,
                data: body,
                headers: Headers.fromMap(<String, List<String>>{
                  Headers.contentTypeHeader: <String>[mime],
                }),
              ),
            );
          }
        },
      ),
    );
    return loadReleaseNotes(
      url: Uri.parse('https://example.invalid/changelog.json'),
      build: build,
      locale: locale,
      bundle: _NotesBundle(bundled),
      client: dio,
    );
  }

  test('GitHub plain text accepts lists and the requested translation',
      () async {
    expect(await resolve(), (version: '2.1.1', content: '• 修正公車\n• 改善提示'));
  });
  test('JSON strings and missing locales fall back to published English',
      () async {
    expect(
      await resolve(mime: 'application/json', locale: 'ja'),
      (version: '2.1.1', content: 'Fix bus'),
    );
  });
  test('invalid or empty translations try the next language', () {
    expect(
      parseReleaseNotes(
        '{"20106":{"ja":["",null],"en-US":"  ","zh-TW":"更新"}}',
        build,
        'ja',
      ),
      (version: null, content: '更新'),
    );
  });
  test('HTML, bad status, malformed shapes and missing builds use local notes',
      () async {
    const ReleaseNotes local = (version: '2.1.1', content: '本機說明');
    expect(await resolve(mime: 'text/html'), local);
    expect(await resolve(status: 404), local);
    for (final String body in <String>[
      '<!DOCTYPE html>',
      'null',
      '[]',
      '{}',
      '{"20106":[]}',
      '{"20105":{"en-US":"Wrong build"}}',
      '{"20106":{"zh-TW":[null],"en-US":[]}}',
    ]) {
      expect(await resolve(body: body), local, reason: body);
    }
  });
  test('DNS failure uses the matching build in the bundle', () async {
    expect(await resolve(offline: true), (version: '2.1.1', content: '本機說明'));
  });

  testWidgets('a stalled download is cancelled and uses bundled notes',
      (WidgetTester tester) async {
    final Dio client = Dio();
    addTearDown(() => client.close(force: true));
    late CancelToken token;
    client.interceptors.add(
      InterceptorsWrapper(
        onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
          token = options.cancelToken!;
        },
      ),
    );
    final Future<ReleaseNotes?> result = loadReleaseNotes(
      url: Uri.parse('https://example.invalid/changelog.json'),
      build: build,
      locale: 'zh-TW',
      bundle: _NotesBundle(bundled),
      client: client,
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 6));
    expect(token.isCancelled, isTrue);
    expect(await result, (version: '2.1.1', content: '本機說明'));
  });

  final _Platform platform = _Platform();
  setUpAll(() => injector.registerSingleton<PlatformUtil>(() => platform));
  setUp(() {
    platform.url = null;
    PackageInfo.setMockInitialValues(
      appName: 'NSYSU AP',
      packageName: 'com.nsysu.ap',
      version: '2.1.0',
      buildNumber: '20102',
      buildSignature: '',
    );
  });
  // Flutter's HTTP test binding returns 400 for network requests.
  Future<void> openDialog(
    WidgetTester tester, {
    required bool force,
    required String asset,
    required String fallback,
    int code = build,
  }) async {
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          home: DefaultAssetBundle(
            bundle: _NotesBundle(asset),
            child: Builder(
              builder: (BuildContext context) => TextButton(
                onPressed: () => DialogUtils.showNewVersionContent(
                  context: context,
                  appName: 'NSYSU AP',
                  iOSAppId: '1467522198',
                  defaultUrl:
                      'https://github.com/nsysu-code-club/NSYSU-AP/releases/latest',
                  githubRepositoryName: 'nsysu-code-club/NSYSU-AP',
                  versionInfo: VersionInfo(
                    code: code,
                    isForceUpdate: force,
                    content: fallback,
                  ),
                ),
                child: const Text('Check'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
  }

  for (final bool force in <bool>[false, true]) {
    testWidgets('offline update action opens the store (force=$force)',
        (WidgetTester tester) async {
      await openDialog(
        tester,
        force: force,
        asset: force ? '{}' : bundled,
        fallback: force ? 'Cached update' : '',
      );
      final Finder dialog = find.byType(AlertDialog);
      expect(dialog, findsOneWidget);
      final String message = tester
          .widgetList<RichText>(
            find.descendant(of: dialog, matching: find.byType(RichText)),
          )
          .map((RichText widget) => widget.text.toPlainText())
          .singleWhere(
            (String text) => text.contains(force ? '#20106' : 'v2.1.1'),
          );
      expect(
        message,
        force ? contains('Cached update') : matches('Bundled notes|本機說明'),
      );
      await tester.tap(
        find.descendant(
          of: dialog,
          matching: force ? find.byType(TextButton) : find.byType(FilledButton),
        ),
      );
      final String expected = Platform.isMacOS || Platform.isIOS
          ? 'https://apps.apple.com/app/id1467522198'
          : Platform.isAndroid
              ? 'market://details?id=com.nsysu.ap'
              : 'https://github.com/nsysu-code-club/NSYSU-AP/releases/latest';
      expect(platform.url, expected);
    });
  }
  testWidgets('no notes still shows the target build and update button',
      (WidgetTester tester) async {
    await openDialog(tester, force: false, asset: 'bad json', fallback: '');
    expect(find.textContaining('#20106', findRichText: true), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget);
  });
  testWidgets('installed target build does not prompt',
      (WidgetTester tester) async {
    await openDialog(
      tester,
      force: false,
      asset: '{}',
      fallback: '',
      code: 20102,
    );
    expect(find.byType(AlertDialog), findsNothing);
  });
}
