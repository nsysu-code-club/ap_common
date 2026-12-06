import 'dart:async';

import 'package:ap_common/ap_common.dart';
import 'package:ap_common_example/app.dart';
import 'package:ap_common_example/pages/home_page.dart';
import 'package:ap_common_example/res/assets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  testWidgets('logout discards old photos and keeps newer routes open',
      (WidgetTester tester) async {
    tester.platformDispatcher.localesTestValue = const <Locale>[
      Locale('zh', 'TW'),
    ];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(450, 900);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    registerOneForAll();
    registerApCommonService();
    final List<Completer<http.Response>> pictures =
        <Completer<http.Response>>[];
    bool clearingWidget = false;
    final Completer<void> clearWidget = Completer<void>();
    const MethodChannel plugin = MethodChannel('ap_common_plugin');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(plugin,
        (MethodCall call) async {
      if (call.method == 'clearUserInfoWidget') {
        clearingWidget = true;
        await clearWidget.future;
      }
      return null;
    });
    AnnouncementHelper.instance.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (RequestOptions request, RequestInterceptorHandler handler) {
          handler.resolve(
            Response<Map<String, dynamic>>(
              requestOptions: request,
              statusCode: 204,
            ),
          );
        },
      ),
    );
    addTearDown(() {
      tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(plugin, null);
      AnnouncementHelper.reInstance();
    });
    await tester.runAsync(() async {
      await rootBundle.loadString(FileAssets.userInfo);
      await rootBundle.loadString(FileAssets.courses);
    });
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    final HomePageState home =
        tester.state<HomePageState>(find.byType(HomePage));

    Future<void> beginLogin() => http.runWithClient(home.openLoginPage, () {
          return MockClient((http.Request request) {
            final Completer<http.Response> reply = Completer<http.Response>();
            pictures.add(reply);
            return reply.future;
          });
        });

    Future<void> acceptLogin(Future<void> loginPage) async {
      Navigator.of(home.context).pop(true);
      await loginPage;
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();
    }

    final Future<void> firstLogin = beginLogin();
    await tester.pumpAndSettle();
    await acceptLogin(firstLogin);
    expect(pictures, hasLength(1));
    await tester.tap(find.byType(DrawerButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(ApIcon.powerSettingsNew));
    await tester.pumpAndSettle();
    expect(clearingWidget, isTrue);
    expect(home.isLogin, isFalse);
    expect(home.userInfo, isNull);
    expect(find.byType(Drawer), findsNothing);

    // Reopen login before the old platform cleanup completes.
    final Future<void> nextLogin = beginLogin();
    await tester.pumpAndSettle();
    clearWidget.complete();
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsWidgets);
    await acceptLogin(nextLogin);
    expect(pictures, hasLength(2));

    final UserInfo? current = home.userInfo;
    expect(current, isNotNull);
    pictures.first.complete(
      http.Response.bytes(
        <int>[1, 2, 3],
        200,
        headers: <String, String>{'content-type': 'image/png'},
      ),
    );
    await tester.pump();
    expect(home.userInfo, same(current));
    expect(home.userInfo?.pictureBytes, isNull);

    // A transport error on the current request keeps the default avatar.
    pictures.last.completeError(http.ClientException('unavailable'));
    await tester.pump();
    expect(home.userInfo, same(current));
    tester.view.physicalSize = const Size(1200, 900);
    await tester.pumpAndSettle();
    expect(find.byType(DrawerButton), findsNothing);
    await tester.tap(find.byIcon(ApIcon.powerSettingsNew));
    await tester.pumpAndSettle();
    expect(home.mounted, isTrue);
    expect(home.isLogin, isFalse);
    expect(tester.takeException(), isNull);
  });
}
