import 'dart:async';
import 'dart:developer';

import 'package:ap_common_firebase/src/utils/firebase_crashlytics_utils.dart';
import 'package:ap_common_firebase/src/utils/firebase_utils.dart';
import 'package:ap_common_firebase/src/utils/messaging_token_registration.dart';
import 'package:ap_common_flutter_core/ap_common_flutter_core.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

export 'package:firebase_messaging/firebase_messaging.dart';

const int notifyId = 9919;
const String notifyAndroidChannelId = '1000';
const String androidChannelDescription = 'FCM';

class FirebaseMessagingUtils {
  FirebaseMessagingUtils() {
    if (isSupported) {
      messaging = FirebaseMessaging.instance;
    }
  }

  static FirebaseMessagingUtils? _instance;

  //ignore: prefer_constructors_over_static_methods
  static FirebaseMessagingUtils get instance {
    return _instance ??= FirebaseMessagingUtils();
  }

  static bool get isSupported =>
      kIsWeb || defaultTargetPlatform == TargetPlatform.android || _usesApns;

  static bool get _usesApns =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  Future<bool> isBrowserSupported() {
    return FirebaseMessaging.instance.isSupported();
  }

  FirebaseMessaging? messaging;

  /// The current FCM token, available after [init] completes.
  String? token;

  Future<void>? _initialization;
  Function(RemoteMessage)? _onClick;
  bool _customOnClickAction = false;
  ValueChanged<String?>? _onTokenChanged;

  Future<void> init({
    Function(RemoteMessage)? onClick,
    String? vapidKey,
    bool customOnClickAction = false,
    ValueChanged<String?>? onTokenChanged,
  }) {
    _onClick = onClick;
    _customOnClickAction = customOnClickAction;
    _onTokenChanged = onTokenChanged;
    onTokenChanged?.call(token);
    return _initialization ??= _initialize(vapidKey);
  }

  Future<void> _initialize(String? vapidKey) async {
    if (!isSupported || !(await isBrowserSupported())) return;
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.notification != null) {
        log('onMessage: $message');
        NotificationUtil.instance.show(
          id: notifyId,
          androidChannelId: notifyAndroidChannelId,
          androidChannelDescription: androidChannelDescription,
          title: message.notification!.title ?? '',
          content: message.notification!.body ?? '',
          onSelectNotification: () async {
            await navigateToItemDetail(
              message,
              _onClick,
              _customOnClickAction,
            );
          },
        );
      }
    });
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) async {
      log('onMessageOpenedApp: $message');
      await navigateToItemDetail(
        message,
        _onClick,
        _customOnClickAction,
      );
    });
    FirebaseMessaging.onBackgroundMessage((RemoteMessage message) async {
      log('onBackgroundMessage: $message');
      await navigateToItemDetail(
        message,
        _onClick,
        _customOnClickAction,
      );
    });
    final FirebaseMessaging? client = messaging;
    if (client == null) return;
    await MessagingTokenRegistration(
      messaging: client,
      vapidKey: vapidKey,
      requiresApns: _usesApns,
      onlineChanges: Connectivity().onConnectivityChanged.map(
            (List<ConnectivityResult> connections) => connections
                .any((ConnectivityResult r) => r != ConnectivityResult.none),
          ),
      onToken: (String? value) {
        token = value;
        _onTokenChanged?.call(value);
      },
      onPermission: (bool allowed) => unawaited(_recordPermission(allowed)),
      onDiagnostic: (String message) => unawaited(_logDiagnostic(message)),
    ).start();
  }

  Future<void> _recordPermission(bool allowed) async {
    try {
      await AnalyticsUtil.instance.setUserProperty(
        AnalyticsConstants.hasEnableNotification,
        allowed.toString(),
      );
    } catch (error) {
      log(
        'Could not record notification permission: ${error.runtimeType}',
        name: 'firebase',
      );
    }
  }

  Future<void> _logDiagnostic(String message) async {
    log(message, name: 'firebase');
    if (!FirebaseCrashlyticsUtils.isSupported) return;
    try {
      await CrashlyticsUtil.instance.log(message);
    } catch (error) {
      log(
        'Could not record registration diagnostic: ${error.runtimeType}',
        name: 'firebase',
      );
    }
  }

  Future<void> navigateToItemDetail(
    RemoteMessage message,
    Function(RemoteMessage)? onClick,
    bool customOnClickAction,
  ) async {
    final Map<String, dynamic> data = message.data;
    if (customOnClickAction) {
      onClick?.call(message);
    } else if (data['type'] == '1') {
      launchUrl(
        Uri.parse(data['url'] as String),
      );
    } else {
      onClick?.call(message);
    }
  }
}
