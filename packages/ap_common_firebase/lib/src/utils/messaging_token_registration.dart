import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

enum _Failure {
  apnsPending,
  offline,
  serviceUnavailable,
  missingService,
  other
}

_Failure _classify(Object error) {
  final String description = error.toString().toLowerCase();
  if (description.contains('missing_instanceid_service')) {
    return _Failure.missingService;
  }
  if (description.contains('apns-token-not-set')) return _Failure.apnsPending;
  if (error is SocketException ||
      description.contains('offline') ||
      description.contains('network-request-failed') ||
      description.contains('network_error') ||
      description.contains('-1009')) {
    return _Failure.offline;
  }
  if (description.contains('service_not_available') ||
      description.contains('service-unavailable') ||
      description.contains('unavailable')) {
    return _Failure.serviceUnavailable;
  }
  return _Failure.other;
}

/// Owns the app-lifetime token subscription and serializes registration.
class MessagingTokenRegistration with WidgetsBindingObserver {
  MessagingTokenRegistration({
    required this.messaging,
    required this.requiresApns,
    required this.onlineChanges,
    required this.onToken,
    required this.onPermission,
    required this.onDiagnostic,
    this.vapidKey,
  });

  final FirebaseMessaging messaging;
  final bool requiresApns;
  final String? vapidKey;
  final Stream<bool> onlineChanges;
  final ValueChanged<String?> onToken;
  final ValueChanged<bool> onPermission;
  final ValueChanged<String> onDiagnostic;

  static const List<Duration> _delays = <Duration>[
    Duration(seconds: 2),
    Duration(seconds: 8),
    Duration(seconds: 30),
  ];

  StreamSubscription<String>? _refresh;
  StreamSubscription<bool>? _connectivity;
  Timer? _retry;
  int _retries = 0;
  int _revision = 0;
  bool _busy = false;
  bool _checkAfterAttempt = false;
  bool _requestPermission = true;
  bool? _authorized;
  bool? _online;
  bool _missingService = false;
  bool _needsToken = true;
  bool _disposed = false;

  Future<void> start() async {
    WidgetsBinding.instance.addObserver(this);
    _connectivity = onlineChanges.distinct().listen(
      (bool online) {
        final bool reconnected = _online == false && online;
        _online = online;
        if (!online) _retry?.cancel();
        if (reconnected && _needsToken) _restart();
      },
      onError: (Object error) => _diagnose('connectivity', error),
    );
    await _attempt();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _restart();
  }

  void _restart() {
    if (_busy) {
      _checkAfterAttempt = true;
      return;
    }
    _retry?.cancel();
    _retries = 0;
    unawaited(_attempt());
  }

  Future<void> _attempt() async {
    if (_disposed || _missingService || _busy) return;
    _busy = true;
    final int revision = _revision;
    try {
      final NotificationSettings settings = _requestPermission
          ? await messaging.requestPermission()
          : await messaging.getNotificationSettings();
      if (_disposed) return;
      _requestPermission = false;
      final bool allowed =
          settings.authorizationStatus == AuthorizationStatus.authorized ||
              settings.authorizationStatus == AuthorizationStatus.provisional;
      if (_authorized != allowed) {
        _authorized = allowed;
        onPermission(allowed);
      }
      if (!allowed) {
        _needsToken = true;
        onToken(null);
        return;
      }
      _refresh ??= messaging.onTokenRefresh.listen(
        (String value) {
          if (_authorized == true && !_missingService && value.isNotEmpty) {
            _revision++;
            _accept(value);
          }
        },
        onError: _failure,
      );
      if (!_needsToken || _online == false) return;
      if (requiresApns && (await messaging.getAPNSToken()) == null) {
        if (_revision == revision && !_disposed) _defer(_Failure.apnsPending);
        return;
      }
      final String? value = await messaging.getToken(vapidKey: vapidKey);
      if (_revision != revision || _disposed || _missingService) return;
      if (value == null || value.isEmpty) {
        _defer(_Failure.other);
      } else {
        _accept(value);
      }
    } catch (error) {
      if (_revision == revision && !_disposed) _failure(error);
    } finally {
      _busy = false;
      if (_checkAfterAttempt) {
        _checkAfterAttempt = false;
        _restart();
      }
    }
  }

  void _accept(String value) {
    _needsToken = false;
    _retry?.cancel();
    _retries = 0;
    onToken(value);
  }

  void _diagnose(String reason, Object error) {
    final String code = switch (error) {
      FirebaseException() => error.code,
      PlatformException() => error.code,
      _ => error.runtimeType.toString(),
    };
    onDiagnostic('FCM registration: $reason ($code)');
  }

  void _failure(Object error) {
    if (_disposed || _missingService) return;
    final _Failure reason = _classify(error);
    _diagnose(reason.name, error);
    if (reason == _Failure.missingService) {
      _missingService = true;
      _retry?.cancel();
      onToken(null);
      return;
    }
    _scheduleRetry();
  }

  void _defer(_Failure reason) {
    onDiagnostic('FCM registration: ${reason.name}');
    _scheduleRetry();
  }

  void _scheduleRetry() {
    _needsToken = true;
    if (_retry?.isActive == true ||
        _online == false ||
        _retries == _delays.length) {
      return;
    }
    _retry = Timer(_delays[_retries++], _attempt);
  }

  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _retry?.cancel();
    unawaited(_refresh?.cancel());
    unawaited(_connectivity?.cancel());
  }
}
