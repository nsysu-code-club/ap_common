import 'dart:async';
import 'dart:convert';

import 'package:ap_common_flutter_core/ap_common_flutter_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

typedef ReleaseNotes = ({String? version, String? content});

ReleaseNotes? parseReleaseNotes(String source, int build, String locale) {
  final Object? json;
  try {
    json = jsonDecode(source);
  } on FormatException {
    return null;
  }
  if (json is! Map<String, dynamic>) return null;
  final Object? entry = json['$build'];
  if (entry is! Map<String, dynamic>) return null;

  final Object? name = entry['version'];
  final String? version =
      name is String && name.trim().isNotEmpty ? name.trim() : null;
  for (final String language in <String>{locale, 'en-US', 'zh-TW'}) {
    final Object? value = entry[language];
    if (value is String && value.trim().isNotEmpty) {
      return (version: version, content: value.trim());
    }
    if (value is List<dynamic> && value.every((Object? e) => e is String)) {
      final String content = value
          .cast<String>()
          .map((String line) => line.trim())
          .where((String line) => line.isNotEmpty)
          .map((String line) => '• $line')
          .join('\n');
      if (content.isNotEmpty) return (version: version, content: content);
    }
  }
  return (version: version, content: null);
}

Future<ReleaseNotes?> loadReleaseNotes({
  required Uri url,
  required int build,
  required String locale,
  required AssetBundle bundle,
  Dio? client,
}) async {
  const Duration timeout = Duration(seconds: 5);
  final Dio dio = client ?? Dio();
  final CancelToken cancel = CancelToken();
  ReleaseNotes? remote;
  try {
    final Response<String> response = await dio
        .getUri<String>(
          url,
          options: Options(responseType: ResponseType.plain),
          cancelToken: cancel,
        )
        .timeout(timeout);
    final String? mime = response.headers[Headers.contentTypeHeader]
        ?.join(',')
        .split(';')
        .first
        .trim()
        .toLowerCase();
    final String? body = response.data;
    // GitHub Raw serves JSON files as text/plain.
    if (response.statusCode == 200 &&
        body != null &&
        (mime == null ||
            mime == 'text/plain' ||
            mime == 'application/json' ||
            mime.endsWith('+json'))) {
      remote = parseReleaseNotes(body, build, locale);
    }
  } on DioException {
    // The bundled notes remain available when the host cannot be reached.
  } on TimeoutException {
    cancel.cancel('Release notes timed out');
  } finally {
    if (client == null) dio.close(force: true);
  }
  if (remote?.content != null) return remote;
  try {
    final ReleaseNotes? local = parseReleaseNotes(
      await bundle.loadString('changelog.json'),
      build,
      locale,
    );
    return (
      version: remote?.version ?? local?.version,
      content: local?.content
    );
    // Flutter reports a missing optional bundle asset as a FlutterError.
    // ignore: avoid_catching_errors
  } on FlutterError {
    return remote;
  } on FormatException {
    return remote;
  }
}
