import 'dart:async';

import 'package:ap_common_firebase/ap_common_firebase.dart';
import 'package:ap_common_firebase/src/utils/messaging_token_registration.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _Settings extends Fake implements NotificationSettings {
  @override
  AuthorizationStatus authorizationStatus = AuthorizationStatus.authorized;
}

class _Messaging extends Fake implements FirebaseMessaging {
  final _Settings settings = _Settings();
  final StreamController<String> refresh = StreamController<String>.broadcast();
  String? apns = 'apns';
  int prompts = 0;
  int apnsChecks = 0;
  int requests = 0;
  Future<String?> Function() fetch = () async => 'initial';

  @override
  Future<NotificationSettings> requestPermission({
    bool alert = true,
    bool announcement = false,
    bool badge = true,
    bool carPlay = false,
    bool criticalAlert = false,
    bool provisional = false,
    bool sound = true,
    bool providesAppNotificationSettings = false,
  }) async {
    prompts++;
    return settings;
  }

  @override
  Future<NotificationSettings> getNotificationSettings() async => settings;

  @override
  Future<String?> getAPNSToken() async {
    apnsChecks++;
    return apns;
  }

  @override
  Future<String?> getToken({String? vapidKey}) {
    requests++;
    return fetch();
  }

  @override
  Stream<String> get onTokenRefresh => refresh.stream;
}

void main() {
  late _Messaging client;
  late StreamController<bool> online;
  late List<String?> tokens;
  late List<String> diagnostics;
  late MessagingTokenRegistration registration;

  Future<void> start({bool apple = false}) {
    registration = MessagingTokenRegistration(
      messaging: client,
      requiresApns: apple,
      onlineChanges: online.stream,
      onToken: tokens.add,
      onDiagnostic: diagnostics.add,
      onPermission: (_) {},
    );
    return registration.start();
  }

  setUp(() {
    client = _Messaging();
    online = StreamController<bool>.broadcast(sync: true);
    tokens = <String?>[];
    diagnostics = <String>[];
  });

  tearDown(() async {
    registration.dispose();
    await online.close();
    await client.refresh.close();
  });

  testWidgets('Apple waits for APNs before fetching a provisional token',
      (WidgetTester tester) async {
    client.apns = null;
    client.settings.authorizationStatus = AuthorizationStatus.provisional;
    await start(apple: true);
    expect(client.requests, 0);
    expect(diagnostics.single, contains('apnsPending'));
    client.apns = 'ready';
    await tester.pump(const Duration(seconds: 2));
    expect(tokens, <String>['initial']);
    expect(client.prompts, 1);
  });

  testWidgets('newer SDK rotation wins over an in-flight lookup',
      (WidgetTester tester) async {
    final Completer<String> pending = Completer<String>();
    client.fetch = () => pending.future;
    final Future<void> initial = start();
    await tester.pump();
    client.refresh.add('rotated');
    await tester.pump();
    pending.complete('obsolete');
    await initial;
    expect(tokens, <String>['rotated']);
    expect(client.apnsChecks, 0);
  });

  testWidgets('a refresh recovers a failed first fetch and cancels the timer',
      (WidgetTester tester) async {
    client.fetch = () async => throw FirebaseException(
          plugin: 'firebase_messaging',
          code: 'unknown',
          message: 'An unknown error has occurred.',
        );
    await start(apple: true);
    expect(diagnostics.single, contains('other (unknown)'));
    client.refresh.add('recovered');
    await tester.pump();
    await tester.pump(const Duration(minutes: 1));
    expect(client.requests, 1);
    expect(tokens, <String>['recovered']);
  });

  testWidgets('service outage has three retries and can recover on resume',
      (WidgetTester tester) async {
    client.fetch = () async => throw FirebaseException(
          plugin: 'firebase_messaging',
          code: 'unknown',
          message: 'java.io.IOException: SERVICE_NOT_AVAILABLE',
        );
    await start();
    for (final int seconds in <int>[2, 8, 30, 60]) {
      await tester.pump(Duration(seconds: seconds));
    }
    expect(client.requests, 4);
    expect(diagnostics.first, contains('serviceUnavailable (unknown)'));
    client.fetch = () async => 'recovered';
    registration.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await tester.pump();
    expect(tokens, <String>['recovered']);
    expect(client.prompts, 1);
  });

  testWidgets('offline pauses retries and reconnect starts a single fetch',
      (WidgetTester tester) async {
    client.fetch = () async => throw FirebaseException(
          plugin: 'firebase_messaging',
          code: 'unknown',
          message: 'The Internet connection appears to be offline.',
        );
    await start(apple: true);
    expect(diagnostics.single, contains('offline (unknown)'));
    online.add(false);
    await tester.pump();
    await tester.pump(const Duration(minutes: 1));
    expect(client.requests, 1);
    client.fetch = () async => 'online';
    online
      ..add(true)
      ..add(true);
    await tester.pump();
    expect(client.requests, 2);
    expect(tokens, <String>['online']);
  });

  testWidgets('airplane-mode launch defers APNs and FCM until online',
      (WidgetTester tester) async {
    final Future<void> launch = start(apple: true);
    online.add(false);
    await launch;
    await tester.pump(const Duration(minutes: 2));
    expect(client.apnsChecks, 0);
    expect(client.requests, 0);
    online.add(true);
    await tester.pump();
    expect(client.apnsChecks, 1);
    expect(tokens, <String>['initial']);
  });

  testWidgets('a resume during an SDK lookup rechecks permission',
      (WidgetTester tester) async {
    final Completer<String> pending = Completer<String>();
    client.fetch = () => pending.future;
    final Future<void> launch = start();
    await tester.pump();
    client.settings.authorizationStatus = AuthorizationStatus.denied;
    registration.didChangeAppLifecycleState(AppLifecycleState.resumed);
    pending.complete('initial');
    await launch;
    await tester.pump();
    expect(tokens.last, isNull);
    expect(client.requests, 1);
    expect(client.prompts, 1);
  });

  testWidgets('missing Instance ID service disables this session',
      (WidgetTester tester) async {
    client.fetch = () async => throw FirebaseException(
          plugin: 'firebase_messaging',
          code: 'unknown',
          message: 'java.io.IOException: MISSING_INSTANCEID_SERVICE',
        );
    await start();
    expect(diagnostics.single, contains('missingService (unknown)'));
    online
      ..add(false)
      ..add(true);
    registration.didChangeAppLifecycleState(AppLifecycleState.resumed);
    client.refresh.add('ignored');
    await tester.pump(const Duration(minutes: 1));
    expect(tokens, <String?>[null]);
    expect(client.requests, 1);
  });

  testWidgets('grant and revoke in Settings update registration on resume',
      (WidgetTester tester) async {
    client.settings.authorizationStatus = AuthorizationStatus.denied;
    await start(apple: true);
    expect(client.apnsChecks, 0);
    expect(client.requests, 0);
    client.settings.authorizationStatus = AuthorizationStatus.authorized;
    registration.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await tester.pump();
    client.refresh.add('rotated');
    await tester.pump();
    client.settings.authorizationStatus = AuthorizationStatus.denied;
    registration.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await tester.pump();
    client.refresh.add('ignored');
    await tester.pump();
    expect(tokens, <String?>[null, 'initial', 'rotated', null]);
    expect(client.prompts, 1);
  });
}
