import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' show Locale;

import 'package:ap_common_flutter_core/ap_common_flutter_core.dart';

enum AnnouncementLoginType {
  /// Legacy username/password sign-in. The announcement Worker no longer
  /// supports it; the value stays so stored indexes keep their meaning.
  normal,
  google,
  apple,
}

extension DioExceptionExtension on DioException {
  bool get isUnauthorized =>
      type == DioExceptionType.badResponse && response?.statusCode == 401;

  bool get isNotPermission =>
      type == DioExceptionType.badResponse && response?.statusCode == 403;

  bool get isNotFoundAnnouncement =>
      type == DioExceptionType.badResponse && response?.statusCode == 404;

  /// `error.code` from the Worker's `{"error": {"code", "message"}}` body.
  String? get apiErrorCode => _apiError?['code'] as String?;

  /// `error.message` from the Worker's error body.
  String? get apiErrorMessage => _apiError?['message'] as String?;

  Map<String, dynamic>? get _apiError {
    Object? data = response?.data;
    if (data is String) {
      try {
        data = jsonDecode(data);
      } on FormatException {
        return null;
      }
    }
    if (data is Map<String, dynamic> && data['error'] is Map<String, dynamic>) {
      return data['error'] as Map<String, dynamic>;
    }
    return null;
  }

  bool get isUnsupportedApiVersion =>
      apiErrorCode == AnnouncementHelper.unsupportedApiVersionCode;
}

class AnnouncementHelper {
  AnnouncementHelper() {
    dio = Dio(
      BaseOptions(
        baseUrl: 'https://$host/$tag',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: <String, String>{apiVersionHeader: '$apiVersion'},
      ),
    );
  }

  // ignore: prefer_constructors_over_static_methods
  static AnnouncementHelper get instance {
    return _instance ??= AnnouncementHelper();
  }

  static const int useDataError = 1401;
  static const int tokenExpire = 401;
  static const int notPermission = 403;
  static const int notFoundData = 404;

  /// API contract version this package speaks. Version 2 accepts only covers
  /// uploaded through the Worker's `/images` endpoint.
  static const int apiVersion = 2;
  static const String apiVersionHeader = 'X-AP-API-Version';
  static const String unsupportedApiVersionCode = 'UNSUPPORTED_API_VERSION';

  static AnnouncementHelper? _instance;

  /// Announcement Worker. Apps may override it with [reInstance].
  static String host = 'ap.nsysu.club';
  static String tag = 'ap';

  late Dio dio;

  int _sessionGeneration = 0;

  AnnouncementLoginType loginType = AnnouncementLoginType.normal;

  /// Username of the removed username/password sign-in.
  @Deprecated('Username/password sign-in was removed. Will be removed in 2.0.')
  String? username;

  /// Password of the removed username/password sign-in.
  @Deprecated('Username/password sign-in was removed. Will be removed in 2.0.')
  String? password;

  String? code;

  /// Returns a fresh Google ID token, for example from
  /// `GoogleSignIn.signInSilently()`. Google ID tokens expire after about an
  /// hour, so re-sending the stored one fails once the session expires.
  Future<String?> Function()? refreshGoogleIdToken;

  ///organization tag name
  String? organization;

  ///Apple bundle identifier for apple sign in
  String? appleBundleId;

  ///firebase cloud message token
  String? fcmToken;

  static void reInstance({
    String? host,
    String? tag,
  }) {
    if (host != null) AnnouncementHelper.host = host;
    if (tag != null) AnnouncementHelper.tag = tag;
    final AnnouncementHelper? previous = _instance;
    final AnnouncementHelper next = AnnouncementHelper();
    if (previous != null) {
      // Keep the caller's configuration; only the endpoint changes.
      for (final String name in <String>['locale', 'Authorization']) {
        final Object? value = previous.dio.options.headers[name];
        if (value != null) next.dio.options.headers[name] = value;
      }
      next
        ..loginType = previous.loginType
        ..code = previous.code
        ..organization = previous.organization
        ..appleBundleId = previous.appleBundleId
        ..fcmToken = previous.fcmToken
        ..refreshGoogleIdToken = previous.refreshGoogleIdToken;
      previous._sessionGeneration++;
    }
    _instance = next;
  }

  void setLocale(Locale locale) {
    dio.options.headers['locale'] =
        locale.languageCode == 'zh' || locale.languageCode == 'en'
            ? locale.languageCode
            : 'en';
  }

  // ---------------------------------------------------------------------------
  // Generic API executor
  // ---------------------------------------------------------------------------

  Future<ApiResult<T>> _execute<T>(
    Future<T> Function() action, {
    bool hasRetried = false,
  }) async {
    final int generation = _sessionGeneration;
    try {
      return ApiSuccess<T>(await action());
    } on DioException catch (e) {
      if (e.isUnauthorized) {
        if (!hasRetried && generation == _sessionGeneration) {
          final ApiResult<bool> reLoginResult = await reLogin();
          if (generation == _sessionGeneration &&
              reLoginResult is ApiSuccess<bool>) {
            return _execute(action, hasRetried: true);
          }
        }
        return ApiError<T>(
          GeneralResponse(
            statusCode: tokenExpire,
            message: ap.loginFail,
          ),
        );
      }
      if (e.isNotPermission) {
        return ApiError<T>(
          GeneralResponse(
            statusCode: notPermission,
            message: ap.noPermissionHint,
          ),
        );
      }
      if (e.isUnsupportedApiVersion) return ApiError<T>(_updateRequired(e));
      if (e.isNotFoundAnnouncement) {
        return ApiError<T>(
          GeneralResponse(
            statusCode: notFoundData,
            message: ap.notFoundData,
          ),
        );
      }
      // Other Worker rejections, e.g. 413 image too large, 415 unsupported
      // image, 503 uploads paused, carry a readable message.
      if (e.response?.statusCode case final int status
          when e.apiErrorMessage != null) {
        return ApiError<T>(
          GeneralResponse(statusCode: status, message: e.apiErrorMessage!),
        );
      }
      return ApiFailure<T>(e);
    }
  }

  Future<ApiResult<AnnouncementLoginData>> _executeAuth(
    Future<AnnouncementLoginData> Function() action, {
    required AnnouncementLoginType type,
    String? idToken,
  }) async {
    final int generation = _sessionGeneration;
    try {
      final AnnouncementLoginData data = await action();
      if (generation != _sessionGeneration) {
        return const ApiError<AnnouncementLoginData>(_invalidatedSession);
      }
      setAuthorization(data.key);
      code = idToken;
      loginType = type;
      return ApiSuccess<AnnouncementLoginData>(data);
    } on DioException catch (e) {
      if (generation != _sessionGeneration) {
        return const ApiError<AnnouncementLoginData>(_invalidatedSession);
      }
      if (e.isUnsupportedApiVersion) {
        return ApiError<AnnouncementLoginData>(_updateRequired(e));
      }
      final int? status = e.response?.statusCode;
      // 401 bad token, 403 verified email or domain rejected, 409 an imported
      // account that could not be linked, 503 sign-in not configured.
      if (status != null && <int>[401, 403, 409, 503].contains(status)) {
        final Object? data = e.response?.data;
        final String message =
            e.apiErrorMessage ?? (data is String ? data : ap.loginFail);
        return ApiError<AnnouncementLoginData>(
          GeneralResponse(
            statusCode: status == 401 ? tokenExpire : status,
            message: message,
          ),
        );
      }
      return ApiFailure<AnnouncementLoginData>(e);
    }
  }

  /// The Worker no longer serves this API version; the App must update.
  GeneralResponse _updateRequired(DioException e) => GeneralResponse(
        statusCode: 400,
        message: e.apiErrorMessage ?? ap.somethingError,
      );

  // ---------------------------------------------------------------------------
  // Auth
  // ---------------------------------------------------------------------------

  static const GeneralResponse _invalidatedSession =
      GeneralResponse(statusCode: 401, message: '');

  Future<ApiResult<bool>> reLogin() async {
    final int generation = _sessionGeneration;
    final ApiResult<AnnouncementLoginData> result;
    switch (loginType) {
      case AnnouncementLoginType.normal:
        return const ApiError<bool>(
          GeneralResponse(statusCode: 401, message: ''),
        );
      case AnnouncementLoginType.google:
        final String? fresh = await refreshGoogleIdToken?.call();
        if (generation != _sessionGeneration) {
          return const ApiError<bool>(_invalidatedSession);
        }
        final String? idToken = fresh ?? code;
        if (idToken == null) {
          return const ApiError<bool>(
            GeneralResponse(statusCode: 401, message: ''),
          );
        }
        result = await googleLogin(idToken: idToken);
      case AnnouncementLoginType.apple:
        if (code == null) {
          return const ApiError<bool>(
            GeneralResponse(statusCode: 401, message: ''),
          );
        }
        result = await appleLogin(idToken: code!);
    }
    if (generation != _sessionGeneration) {
      return const ApiError<bool>(_invalidatedSession);
    }
    return switch (result) {
      ApiSuccess<AnnouncementLoginData>(:final AnnouncementLoginData data) =>
        () {
          data.save();
          return const ApiSuccess<bool>(true);
        }(),
      ApiFailure<AnnouncementLoginData>(:final DioException exception) =>
        ApiFailure<bool>(exception),
      ApiError<AnnouncementLoginData>(:final GeneralResponse response) =>
        ApiError<bool>(response),
    };
  }

  /// Username/password sign-in. The announcement Worker has no `/login`
  /// route, so this request fails; use [googleLogin] or [appleLogin].
  @Deprecated('Use googleLogin or appleLogin. Will be removed in 2.0.')
  Future<ApiResult<AnnouncementLoginData>> login({
    required String? username,
    required String? password,
  }) =>
      _executeAuth(() async {
        final Response<Map<String, dynamic>> response = await dio.post(
          '/login',
          data: <String, String?>{
            'username': username,
            'password': password,
            'fcmToken': fcmToken,
          },
        );
        return AnnouncementLoginData.fromJson(response.data!);
      }, type: AnnouncementLoginType.normal,);

  Future<ApiResult<AnnouncementLoginData>> googleLogin({
    required String? idToken,
  }) =>
      _executeAuth(() async {
        final Response<Map<String, dynamic>> response = await dio.post(
          '/oauth2/google/token',
          data: <String, String?>{
            'token': idToken,
            'fcmToken': fcmToken,
          },
        );
        return AnnouncementLoginData.fromJson(response.data!);
      }, type: AnnouncementLoginType.google, idToken: idToken,);

  Future<ApiResult<AnnouncementLoginData>> appleLogin({
    required String idToken,
  }) =>
      _executeAuth(() async {
        final Response<Map<String, dynamic>> response = await dio.post(
          '/oauth2/apple/token',
          data: <String, String?>{
            'token': idToken,
            'fcmToken': fcmToken,
            'bundleId': appleBundleId,
          },
        );
        return AnnouncementLoginData.fromJson(response.data!);
      }, type: AnnouncementLoginType.apple, idToken: idToken,);

  // ---------------------------------------------------------------------------
  // Announcements
  // ---------------------------------------------------------------------------

  Future<ApiResult<List<Announcement>>> getAllAnnouncements() =>
      _execute(() async {
        final Response<Map<String, dynamic>> response = await dio.get(
          '/announcements',
        );
        if (response.statusCode == 204) return <Announcement>[];
        final AnnouncementData data = AnnouncementData.fromJson(response.data!);
        return data.sortedData;
      });

  Future<ApiResult<List<Announcement>>> getAnnouncements({
    String? locale,
    List<String>? tags,
    bool sorted = true,
  }) =>
      _execute(() async {
        final Response<Map<String, dynamic>> response = await dio.post(
          '/announcements',
          data: <String, dynamic>{
            'tag': tags ?? <String>[],
            'lang': locale ?? 'zh',
          },
        );
        if (response.statusCode == 204) return <Announcement>[];
        final AnnouncementData data = AnnouncementData.fromJson(response.data!);
        return sorted ? data.sortedData : data.data;
      });

  Future<ApiResult<Announcement>> getAnnouncement({
    required int id,
  }) =>
      _execute(() async {
        final Response<Map<String, dynamic>> response = await dio.get(
          '/announcements/$id',
        );
        return Announcement.fromJson(
          response.data!['data'] as Map<String, dynamic>,
        );
      });

  Future<ApiResult<Response<dynamic>>> addAnnouncement({
    required Announcement data,
    String? languageCode,
  }) =>
      _execute(() async {
        final List<String> currentTags = (data.tags ?? <String>[]).toList();
        currentTags.addAll(
          <String>[
            languageCode ?? 'zh',
            if (organization != null) organization!,
          ],
        );
        final Announcement dataToSend = data.copyWith(tags: currentTags);
        return dio.post(
          '/announcements/add',
          data: dataToSend.toUpdateJson(),
        );
      });

  Future<ApiResult<Response<dynamic>>> updateAnnouncement({
    required Announcement data,
  }) =>
      _execute(() async {
        return dio.put(
          '/announcements/update/${data.id}',
          data: data.toUpdateJson(),
        );
      });

  Future<ApiResult<Response<dynamic>>> deleteAnnouncement({
    required Announcement data,
  }) =>
      _execute(() async {
        return dio.delete(
          '/announcements/delete/${data.id}',
          data: data.toUpdateJson(),
        );
      });

  // ---------------------------------------------------------------------------
  // Applications
  // ---------------------------------------------------------------------------

  Future<ApiResult<List<Announcement>>> getApplications() => _execute(() async {
        final Response<Map<String, dynamic>> response = await dio.get(
          '/application',
        );
        if (response.statusCode == 204) return <Announcement>[];
        final AnnouncementData data = AnnouncementData.fromJson(response.data!);
        return data.sortedData;
      });

  Future<ApiResult<Announcement>> getApplication({
    required String id,
  }) =>
      _execute(() async {
        final Response<Map<String, dynamic>> response = await dio.get(
          '/application/$id',
        );
        return Announcement.fromJson(response.data!);
      });

  Future<ApiResult<Response<dynamic>>> addApplication({
    required Announcement data,
    String? languageCode,
  }) =>
      _execute(() async {
        final List<String> currentTags = (data.tags ?? <String>[]).toList();
        currentTags.addAll(
          <String>[
            languageCode ?? 'zh',
            if (organization != null) organization!,
          ],
        );
        final Announcement dataToSend = data.copyWith(tags: currentTags);
        return dio.post(
          '/application',
          data: dataToSend.toUpdateJson(),
        );
      });

  Future<ApiResult<Response<dynamic>>> approveApplication({
    required String? applicationId,
    String? reviewDescription,
  }) =>
      _execute(() async {
        return dio.put(
          '/application/$applicationId/approve',
          data: <String, String>{
            'description': reviewDescription ?? '',
          },
        );
      });

  Future<ApiResult<Response<dynamic>>> rejectApplication({
    required String? applicationId,
    String? reviewDescription,
  }) =>
      _execute(() async {
        return dio.put(
          '/application/$applicationId/reject',
          data: <String, String>{
            'description': reviewDescription ?? '',
          },
        );
      });

  Future<ApiResult<Response<dynamic>>> removeApplication({
    required String applicationId,
  }) =>
      _execute(() async {
        return dio.delete('/application/$applicationId');
      });

  Future<ApiResult<Response<dynamic>>> updateApplication({
    required Announcement data,
  }) =>
      _execute(() async {
        return dio.put(
          '/application/${data.applicationId}',
          data: data.toUpdateApplicationJson(),
        );
      });

  // ---------------------------------------------------------------------------
  // Blacklist
  // ---------------------------------------------------------------------------

  Future<ApiResult<List<String>>> getBlackList() => _execute(() async {
        final Response<String> response = await dio.get<String>('/ban');
        final List<dynamic> list = jsonDecode(response.data!) as List<dynamic>;
        return list.map((dynamic e) => e as String).toList();
      });

  Future<ApiResult<Response<dynamic>>> addBlackList({
    required String username,
  }) =>
      _execute(() async {
        return dio.post(
          '/ban',
          data: <String, String>{'username': username},
        );
      });

  Future<ApiResult<Response<dynamic>>> removeFromBlackList({
    required String username,
  }) =>
      _execute(() async {
        return dio.delete(
          '/ban',
          data: <String, String>{'username': username},
        );
      });

  // ---------------------------------------------------------------------------
  // Editor Management (Admin only, permission_level >= 2)
  // ---------------------------------------------------------------------------

  Future<ApiResult<List<String>>> getEditorList() => _execute(() async {
        final Response<String> response = await dio.get<String>('/auth/editor');
        final List<dynamic> list = jsonDecode(response.data!) as List<dynamic>;
        return list.map((dynamic e) => e as String).toList();
      });

  Future<ApiResult<Response<dynamic>>> addEditor({
    required String username,
  }) =>
      _execute(() async {
        return dio.post(
          '/auth/editor',
          data: <String, String>{'username': username},
        );
      });

  Future<ApiResult<Response<dynamic>>> removeEditor({
    required String username,
  }) =>
      _execute(() async {
        return dio.delete(
          '/auth/editor',
          data: <String, String>{'username': username},
        );
      });

  // ---------------------------------------------------------------------------
  // Tag Statistics (public)
  // ---------------------------------------------------------------------------

  Future<ApiResult<Map<String, int>>> getTagsCount() => _execute(() async {
        final Response<String> response =
            await dio.get<String>('/announcements/tags');
        final Map<String, dynamic> map =
            jsonDecode(response.data!) as Map<String, dynamic>;
        return map
            .map((String k, dynamic v) => MapEntry<String, int>(k, v as int));
      });

  // ---------------------------------------------------------------------------
  // Images
  // ---------------------------------------------------------------------------

  /// Largest cover the Worker accepts.
  static const int maxImageBytes = 8 * 1024 * 1024;

  /// Uploads a cover through the Worker and returns its `/images/<key>` URL.
  /// The Worker stores the file on ImgBB, so the App needs no ImgBB key.
  Future<ApiResult<String>> uploadImage({required XFile file}) =>
      _execute(() async {
        final Uint8List bytes = await file.readAsBytes();
        final Response<Map<String, dynamic>> response = await dio.post(
          '/images',
          data: Stream<List<int>>.value(bytes),
          options: Options(
            // The Worker detects JPEG, PNG, GIF and WebP from the bytes.
            contentType: 'application/octet-stream',
            headers: <String, Object>{
              Headers.contentLengthHeader: bytes.length,
            },
          ),
        );
        final Object? url = response.data?['url'];
        if (url is! String || url.isEmpty) {
          throw DioException.badResponse(
            statusCode: response.statusCode ?? 500,
            requestOptions: response.requestOptions,
            response: response,
          );
        }
        return url;
      });

  // ---------------------------------------------------------------------------
  // Utilities
  // ---------------------------------------------------------------------------

  void setAuthorization(String? key) {
    dio.options.headers['Authorization'] = 'Bearer $key';
  }

  void clearSetting() {
    _sessionGeneration++;
    // ignore: deprecated_member_use_from_same_package
    username = null;
    // ignore: deprecated_member_use_from_same_package
    password = null;
    code = null;
    loginType = AnnouncementLoginType.normal;
    dio.options.headers.remove('Authorization');
  }
}
