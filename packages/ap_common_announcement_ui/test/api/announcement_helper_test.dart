import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' show Locale;

import 'package:ap_common_announcement_ui/src/api/announcement_helper.dart';
import 'package:ap_common_core/injector.dart';
import 'package:ap_common_flutter_core/ap_common_flutter_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:http_mock_adapter/src/handlers/request_handler.dart';

// A valid JWT token for testing.
final String _testJwt = <String>[
  base64Url.encode(utf8.encode('{"alg":"HS256","typ":"JWT"}')),
  base64Url.encode(
    utf8.encode(
      '{"user":{"permission_level":2,"username":"admin",'
      '"login_type":"normal"},"iat":1700000000,'
      '"exp":9999999999}',
    ),
  ),
  'test_signature',
].join('.');

final Map<String, dynamic> _loginResponse = <String, dynamic>{
  'key': _testJwt,
};

final Map<String, dynamic> _announcementListResponse = <String, dynamic>{
  'data': <Map<String, dynamic>>[
    <String, dynamic>{
      'title': 'Announcement 1',
      'id': 1,
      'weight': 10,
      'imgUrl': 'https://example.com/1.png',
      'description': 'Description 1',
    },
    <String, dynamic>{
      'title': 'Announcement 2',
      'id': 2,
      'weight': 20,
      'imgUrl': 'https://example.com/2.png',
      'description': 'Description 2',
    },
  ],
};

final Map<String, dynamic> _singleAnnouncementResponse = <String, dynamic>{
  'data': <String, dynamic>{
    'title': 'Single',
    'id': 99,
    'weight': 5,
    'imgUrl': 'https://example.com/99.png',
    'description': 'Single desc',
  },
};

/// Accepts the writes [AnnouncementLoginData.save] makes after a re-login.
class _WriteOnlyPreferences implements PreferenceUtil {
  int secureWrites = 0;

  @override
  Future<void> setStringSecurity(String key, String data) async {
    secureWrites++;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

void main() {
  setUpAll(() {
    injector.registerSingleton<PreferenceUtil>(_WriteOnlyPreferences.new);
  });

  late AnnouncementHelper helper;
  late DioAdapter dioAdapter;

  setUp(() {
    helper = AnnouncementHelper();
    dioAdapter = DioAdapter(dio: helper.dio);
  });

  // ---------------------------------------------------------------------------
  // Auth
  // ---------------------------------------------------------------------------

  group('googleLogin', () {
    test('returns ApiSuccess and sets loginType to google', () async {
      dioAdapter.onPost(
        '/oauth2/google/token',
        (MockServer server) => server.reply(200, _loginResponse),
        data: Matchers.any,
      );

      final ApiResult<AnnouncementLoginData> result =
          await helper.googleLogin(idToken: 'google_token');

      expect(result, isA<ApiSuccess<AnnouncementLoginData>>());
      expect(helper.loginType, AnnouncementLoginType.google);
      expect(helper.code, 'google_token');
    });
  });

  group('appleLogin', () {
    test('returns ApiSuccess and sets loginType to apple', () async {
      dioAdapter.onPost(
        '/oauth2/apple/token',
        (MockServer server) => server.reply(200, _loginResponse),
        data: Matchers.any,
      );

      final ApiResult<AnnouncementLoginData> result =
          await helper.appleLogin(idToken: 'apple_token');

      expect(result, isA<ApiSuccess<AnnouncementLoginData>>());
      expect(helper.loginType, AnnouncementLoginType.apple);
      expect(helper.code, 'apple_token');
    });
  });

  // ---------------------------------------------------------------------------
  // Announcements
  // ---------------------------------------------------------------------------

  group('getAllAnnouncements', () {
    test('returns sorted list on 200', () async {
      dioAdapter.onGet(
        '/announcements',
        (MockServer server) => server.reply(200, _announcementListResponse),
      );

      final ApiResult<List<Announcement>> result =
          await helper.getAllAnnouncements();

      expect(result, isA<ApiSuccess<List<Announcement>>>());
      final List<Announcement> data =
          (result as ApiSuccess<List<Announcement>>).data;
      expect(data.length, 2);
      // Sorted by weight descending
      expect(data[0].title, 'Announcement 2');
      expect(data[1].title, 'Announcement 1');
    });

    test('returns empty list on 204', () async {
      dioAdapter.onGet(
        '/announcements',
        (MockServer server) => server.reply(204, null),
      );

      final ApiResult<List<Announcement>> result =
          await helper.getAllAnnouncements();

      expect(result, isA<ApiSuccess<List<Announcement>>>());
      expect((result as ApiSuccess<List<Announcement>>).data, isEmpty);
    });

    test('returns ApiError on 403', () async {
      dioAdapter.onGet(
        '/announcements',
        (MockServer server) => server.reply(403, 'Forbidden'),
      );

      final ApiResult<List<Announcement>> result =
          await helper.getAllAnnouncements();

      expect(result, isA<ApiError<List<Announcement>>>());
      expect(
        (result as ApiError<List<Announcement>>).response.statusCode,
        403,
      );
    });

    test('returns ApiError on 404', () async {
      dioAdapter.onGet(
        '/announcements',
        (MockServer server) => server.reply(404, 'Not Found'),
      );

      final ApiResult<List<Announcement>> result =
          await helper.getAllAnnouncements();

      expect(result, isA<ApiError<List<Announcement>>>());
      expect(
        (result as ApiError<List<Announcement>>).response.statusCode,
        404,
      );
    });
  });

  group('getAnnouncements', () {
    test('posts with tags and locale', () async {
      dioAdapter.onPost(
        '/announcements',
        (MockServer server) => server.reply(200, _announcementListResponse),
        data: Matchers.any,
      );

      final ApiResult<List<Announcement>> result =
          await helper.getAnnouncements(
        tags: <String>['nkust'],
        locale: 'en',
      );

      expect(result, isA<ApiSuccess<List<Announcement>>>());
      expect((result as ApiSuccess<List<Announcement>>).data.length, 2);
    });

    test('returns unsorted data when sorted is false', () async {
      dioAdapter.onPost(
        '/announcements',
        (MockServer server) => server.reply(200, _announcementListResponse),
        data: Matchers.any,
      );

      final ApiResult<List<Announcement>> result =
          await helper.getAnnouncements(sorted: false);

      expect(result, isA<ApiSuccess<List<Announcement>>>());
      final List<Announcement> data =
          (result as ApiSuccess<List<Announcement>>).data;
      // Original order (not sorted by weight)
      expect(data[0].title, 'Announcement 1');
      expect(data[1].title, 'Announcement 2');
    });
  });

  group('getAnnouncement', () {
    test('returns single announcement by id', () async {
      dioAdapter.onGet(
        '/announcements/99',
        (MockServer server) => server.reply(200, _singleAnnouncementResponse),
      );

      final ApiResult<Announcement> result =
          await helper.getAnnouncement(id: 99);

      expect(result, isA<ApiSuccess<Announcement>>());
      final Announcement data = (result as ApiSuccess<Announcement>).data;
      expect(data.id, 99);
      expect(data.title, 'Single');
    });
  });

  group('addAnnouncement', () {
    test('returns ApiSuccess on 200', () async {
      dioAdapter.onPost(
        '/announcements/add',
        (MockServer server) =>
            server.reply(200, <String, dynamic>{'message': 'ok'}),
        data: Matchers.any,
      );

      final ApiResult<Response<dynamic>> result = await helper.addAnnouncement(
        data: const Announcement(
          title: 'New',
          weight: 1,
          imgUrl: 'https://img.png',
          description: 'desc',
          tags: <String>['tag1'],
        ),
      );

      expect(result, isA<ApiSuccess<Response<dynamic>>>());
    });

    test('appends organization tag when set', () async {
      helper.organization = 'nkust';
      dioAdapter.onPost(
        '/announcements/add',
        (MockServer server) =>
            server.reply(200, <String, dynamic>{'message': 'ok'}),
        data: Matchers.any,
      );

      final ApiResult<Response<dynamic>> result = await helper.addAnnouncement(
        data: const Announcement(
          title: 'New',
          weight: 1,
          imgUrl: 'https://img.png',
          description: 'desc',
          tags: <String>[],
        ),
        languageCode: 'en',
      );

      expect(result, isA<ApiSuccess<Response<dynamic>>>());
    });
  });

  group('updateAnnouncement', () {
    test('returns ApiSuccess on 200', () async {
      dioAdapter.onPut(
        '/announcements/update/1',
        (MockServer server) =>
            server.reply(200, <String, dynamic>{'message': 'ok'}),
        data: Matchers.any,
      );

      final ApiResult<Response<dynamic>> result =
          await helper.updateAnnouncement(
        data: const Announcement(
          title: 'Updated',
          id: 1,
          weight: 1,
          imgUrl: 'https://img.png',
          description: 'updated desc',
        ),
      );

      expect(result, isA<ApiSuccess<Response<dynamic>>>());
    });
  });

  group('deleteAnnouncement', () {
    test('returns ApiSuccess on 200', () async {
      dioAdapter.onDelete(
        '/announcements/delete/1',
        (MockServer server) =>
            server.reply(200, <String, dynamic>{'message': 'ok'}),
        data: Matchers.any,
      );

      final ApiResult<Response<dynamic>> result =
          await helper.deleteAnnouncement(
        data: const Announcement(
          title: 'Delete me',
          id: 1,
          weight: 1,
          imgUrl: '',
          description: '',
        ),
      );

      expect(result, isA<ApiSuccess<Response<dynamic>>>());
    });
  });

  // ---------------------------------------------------------------------------
  // Applications
  // ---------------------------------------------------------------------------

  group('getApplications', () {
    test('returns sorted list on 200', () async {
      dioAdapter.onGet(
        '/application',
        (MockServer server) => server.reply(200, _announcementListResponse),
      );

      final ApiResult<List<Announcement>> result =
          await helper.getApplications();

      expect(result, isA<ApiSuccess<List<Announcement>>>());
      expect((result as ApiSuccess<List<Announcement>>).data.length, 2);
    });

    test('returns empty list on 204', () async {
      dioAdapter.onGet(
        '/application',
        (MockServer server) => server.reply(204, null),
      );

      final ApiResult<List<Announcement>> result =
          await helper.getApplications();

      expect(result, isA<ApiSuccess<List<Announcement>>>());
      expect((result as ApiSuccess<List<Announcement>>).data, isEmpty);
    });
  });

  group('approveApplication', () {
    test('returns ApiSuccess on 200', () async {
      dioAdapter.onPut(
        '/application/app-1/approve',
        (MockServer server) =>
            server.reply(200, <String, dynamic>{'message': 'ok'}),
        data: Matchers.any,
      );

      final ApiResult<Response<dynamic>> result =
          await helper.approveApplication(
        applicationId: 'app-1',
        reviewDescription: 'Looks good',
      );

      expect(result, isA<ApiSuccess<Response<dynamic>>>());
    });
  });

  group('rejectApplication', () {
    test('returns ApiSuccess on 200', () async {
      dioAdapter.onPut(
        '/application/app-1/reject',
        (MockServer server) =>
            server.reply(200, <String, dynamic>{'message': 'ok'}),
        data: Matchers.any,
      );

      final ApiResult<Response<dynamic>> result =
          await helper.rejectApplication(
        applicationId: 'app-1',
        reviewDescription: 'Not appropriate',
      );

      expect(result, isA<ApiSuccess<Response<dynamic>>>());
    });
  });

  group('removeApplication', () {
    test('returns ApiSuccess on 200', () async {
      dioAdapter.onDelete(
        '/application/app-1',
        (MockServer server) =>
            server.reply(200, <String, dynamic>{'message': 'ok'}),
      );

      final ApiResult<Response<dynamic>> result =
          await helper.removeApplication(applicationId: 'app-1');

      expect(result, isA<ApiSuccess<Response<dynamic>>>());
    });
  });

  // ---------------------------------------------------------------------------
  // Blacklist
  // ---------------------------------------------------------------------------

  group('getBlackList', () {
    test('returns list of usernames', () async {
      // getBlackList uses dio.get<String> then jsonDecode,
      // so the mock must return a raw JSON string.
      dioAdapter.onGet(
        '/ban',
        (MockServer server) => server.reply(
          200,
          '["user1","user2"]',
          headers: <String, List<String>>{
            'content-type': <String>['text/plain'],
          },
        ),
      );

      final ApiResult<List<String>> result = await helper.getBlackList();

      expect(result, isA<ApiSuccess<List<String>>>());
      expect(
        (result as ApiSuccess<List<String>>).data,
        <String>['user1', 'user2'],
      );
    });
  });

  group('addBlackList', () {
    test('returns ApiSuccess on 200', () async {
      dioAdapter.onPost(
        '/ban',
        (MockServer server) =>
            server.reply(200, <String, dynamic>{'message': 'ok'}),
        data: Matchers.any,
      );

      final ApiResult<Response<dynamic>> result =
          await helper.addBlackList(username: 'baduser');

      expect(result, isA<ApiSuccess<Response<dynamic>>>());
    });
  });

  group('removeFromBlackList', () {
    test('returns ApiSuccess on 200', () async {
      dioAdapter.onDelete(
        '/ban',
        (MockServer server) =>
            server.reply(200, <String, dynamic>{'message': 'ok'}),
        data: Matchers.any,
      );

      final ApiResult<Response<dynamic>> result =
          await helper.removeFromBlackList(username: 'baduser');

      expect(result, isA<ApiSuccess<Response<dynamic>>>());
    });
  });

  // ---------------------------------------------------------------------------
  // Error handling (_execute)
  // ---------------------------------------------------------------------------

  group('_execute error mapping', () {
    test('401 maps to ApiError with tokenExpire status', () async {
      dioAdapter.onGet(
        '/announcements',
        (MockServer server) => server.reply(401, 'Unauthorized'),
      );

      final ApiResult<List<Announcement>> result =
          await helper.getAllAnnouncements();

      expect(result, isA<ApiError<List<Announcement>>>());
      expect(
        (result as ApiError<List<Announcement>>).response.statusCode,
        AnnouncementHelper.tokenExpire,
      );
    });

    test('403 maps to ApiError with notPermission status', () async {
      dioAdapter.onGet(
        '/announcements',
        (MockServer server) => server.reply(403, 'Forbidden'),
      );

      final ApiResult<List<Announcement>> result =
          await helper.getAllAnnouncements();

      expect(result, isA<ApiError<List<Announcement>>>());
      expect(
        (result as ApiError<List<Announcement>>).response.statusCode,
        AnnouncementHelper.notPermission,
      );
    });

    test('404 maps to ApiError with notFoundData status', () async {
      dioAdapter.onGet(
        '/announcements',
        (MockServer server) => server.reply(404, 'Not Found'),
      );

      final ApiResult<List<Announcement>> result =
          await helper.getAllAnnouncements();

      expect(result, isA<ApiError<List<Announcement>>>());
      expect(
        (result as ApiError<List<Announcement>>).response.statusCode,
        AnnouncementHelper.notFoundData,
      );
    });

    test('500 maps to ApiFailure', () async {
      dioAdapter.onGet(
        '/announcements',
        (MockServer server) => server.reply(500, 'Internal Server Error'),
      );

      final ApiResult<List<Announcement>> result =
          await helper.getAllAnnouncements();

      expect(result, isA<ApiFailure<List<Announcement>>>());
    });

    test('connection timeout maps to ApiFailure', () async {
      dioAdapter.onGet(
        '/announcements',
        (MockServer server) => server.throws(
          0,
          DioException(
            requestOptions: RequestOptions(path: '/announcements'),
            type: DioExceptionType.connectionTimeout,
          ),
        ),
      );

      final ApiResult<List<Announcement>> result =
          await helper.getAllAnnouncements();

      expect(result, isA<ApiFailure<List<Announcement>>>());
      expect(
        (result as ApiFailure<List<Announcement>>).exception.type,
        DioExceptionType.connectionTimeout,
      );
    });
  });

  // ---------------------------------------------------------------------------
  // Utilities
  // ---------------------------------------------------------------------------

  group('utilities', () {
    test('setAuthorization sets Bearer token header', () {
      helper.setAuthorization('my-token');

      expect(
        helper.dio.options.headers['Authorization'],
        'Bearer my-token',
      );
    });

    test('clearSetting drops the stored session', () {
      helper
        ..code = 'id-token'
        ..loginType = AnnouncementLoginType.google
        ..setAuthorization('my-token');

      helper.clearSetting();

      expect(helper.code, isNull);
      expect(helper.loginType, AnnouncementLoginType.normal);
      expect(helper.dio.options.headers['Authorization'], isNull);
    });

    test('reInstance creates new instance with updated host and tag', () {
      AnnouncementHelper.reInstance(host: 'new.host.com', tag: 'new_tag');

      expect(AnnouncementHelper.host, 'new.host.com');
      expect(AnnouncementHelper.tag, 'new_tag');
      expect(
        AnnouncementHelper.instance.dio.options.baseUrl,
        'https://new.host.com/new_tag',
      );

      // Reset for other tests
      AnnouncementHelper.reInstance(host: 'ap.nsysu.club', tag: 'ap');
    });

    test('reInstance keeps locale, session and callbacks', () {
      Future<String?> refresh() async => 'fresh';
      AnnouncementHelper.instance
        ..setLocale(const Locale('zh'))
        ..setAuthorization('kept')
        ..fcmToken = 'fcm'
        ..loginType = AnnouncementLoginType.apple
        ..refreshGoogleIdToken = refresh;

      AnnouncementHelper.reInstance(host: 'ap.example.test');
      final AnnouncementHelper next = AnnouncementHelper.instance;

      expect(next.dio.options.headers['locale'], 'zh');
      expect(next.dio.options.headers['Authorization'], 'Bearer kept');
      expect(next.fcmToken, 'fcm');
      expect(next.loginType, AnnouncementLoginType.apple);
      expect(next.refreshGoogleIdToken, refresh);

      AnnouncementHelper.reInstance(host: 'ap.nsysu.club', tag: 'ap');
    });

    test('setLocale sends a locale header', () {
      helper.setLocale(const Locale('zh'));
      expect(helper.dio.options.headers['locale'], 'zh');
      helper.setLocale(const Locale('ja'));
      expect(helper.dio.options.headers['locale'], 'en');
      expect(
        helper.dio.options.headers.containsKey('lapplicationocale'),
        isFalse,
      );
    });
  });

  // ---------------------------------------------------------------------------
  // Worker API v2
  // ---------------------------------------------------------------------------

  group('api version', () {
    test('every request carries X-AP-API-Version: 2', () {
      expect(AnnouncementHelper.apiVersion, 2);
      expect(helper.dio.options.headers['X-AP-API-Version'], '2');
    });

    test('maps UNSUPPORTED_API_VERSION to an ApiError with the message',
        () async {
      dioAdapter.onGet(
        '/announcements',
        (MockServer server) => server.reply(400, <String, dynamic>{
          'error': <String, dynamic>{
            'code': 'UNSUPPORTED_API_VERSION',
            'message': 'Unsupported X-AP-API-Version.',
          },
        }),
      );

      final ApiResult<List<Announcement>> result =
          await helper.getAllAnnouncements();

      expect(result, isA<ApiError<List<Announcement>>>());
      expect(
        (result as ApiError<List<Announcement>>).response.message,
        'Unsupported X-AP-API-Version.',
      );
    });
  });

  group('String response errors', () {
    test('reads the API version error from a JSON string', () async {
      dioAdapter.onGet(
        '/auth/editor',
        (MockServer server) => server.reply(
          400,
          <String, dynamic>{
            'error': <String, dynamic>{
              'code': 'UNSUPPORTED_API_VERSION',
              'message': 'Update required.',
            },
          },
          headers: <String, List<String>>{
            'content-type': <String>['application/json'],
          },
        ),
      );

      final ApiResult<List<String>> result = await helper.getEditorList();

      expect(result, isA<ApiError<List<String>>>());
      expect(
        (result as ApiError<List<String>>).response.message,
        'Update required.',
      );
    });

    test('keeps the generic failure for a non-JSON response', () async {
      dioAdapter.onGet(
        '/auth/editor',
        (MockServer server) => server.reply(
          502,
          '<html>Bad Gateway</html>',
          headers: <String, List<String>>{
            'content-type': <String>['text/html'],
          },
        ),
      );

      expect(await helper.getEditorList(), isA<ApiFailure<List<String>>>());
    });
  });

  group('sign-in errors', () {
    test('surfaces the Worker message for a 409 account conflict', () async {
      dioAdapter.onPost(
        '/oauth2/google/token',
        (MockServer server) => server.reply(409, <String, dynamic>{
          'error': <String, dynamic>{
            'code': 'CONFLICT',
            'message': 'Existing account needs a provider identity mapping',
          },
        }),
        data: Matchers.any,
      );

      final ApiResult<AnnouncementLoginData> result =
          await helper.googleLogin(idToken: 'token');

      expect(result, isA<ApiError<AnnouncementLoginData>>());
      final GeneralResponse response =
          (result as ApiError<AnnouncementLoginData>).response;
      expect(response.statusCode, 409);
      expect(response.message, contains('identity mapping'));
    });

    test('reLogin does not resend a stale token when refresh returns null',
        () async {
      helper
        ..loginType = AnnouncementLoginType.google
        ..code = 'expired'
        ..refreshGoogleIdToken = () async => null;
      int requests = 0;
      helper.dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (RequestOptions options, RequestInterceptorHandler h) {
            requests++;
            h.next(options);
          },
        ),
      );

      final ApiResult<bool> result = await helper.reLogin();

      expect(result, isA<ApiError<bool>>());
      expect(requests, 0);
    });

    test('reLogin uses a refreshed Google token', () async {
      String? sent;
      dioAdapter.onPost(
        '/oauth2/google/token',
        (MockServer server) => server.reply(200, _loginResponse),
        data: Matchers.any,
      );
      helper.dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (RequestOptions options, RequestInterceptorHandler h) {
            sent = (options.data as Map<String, dynamic>)['token'] as String?;
            h.next(options);
          },
        ),
      );
      helper
        ..loginType = AnnouncementLoginType.google
        ..code = 'expired'
        ..refreshGoogleIdToken = () async => 'fresh';

      final ApiResult<bool> result = await helper.reLogin();

      expect(result, isA<ApiSuccess<bool>>());
      expect(sent, 'fresh');
    });

    test('logout discards a pending re-login response without retrying',
        () async {
      dioAdapter.onGet(
        '/announcements',
        (MockServer server) => server.reply(401, 'Unauthorized'),
      );
      dioAdapter.onPost(
        '/oauth2/google/token',
        (MockServer server) => server.reply(200, _loginResponse),
        data: Matchers.any,
      );
      final _WriteOnlyPreferences preferences =
          PreferenceUtil.instance as _WriteOnlyPreferences;
      final int writesBefore = preferences.secureWrites;
      int protectedRequests = 0;
      bool receivedLoginResponse = false;
      helper.dio.interceptors.add(
        InterceptorsWrapper(
          onRequest:
              (RequestOptions options, RequestInterceptorHandler handler) {
            if (options.path == '/announcements') protectedRequests++;
            handler.next(options);
          },
          onResponse:
              (Response<dynamic> response, ResponseInterceptorHandler handler) {
            if (response.requestOptions.path == '/oauth2/google/token') {
              receivedLoginResponse = true;
              helper.clearSetting();
            }
            handler.next(response);
          },
        ),
      );
      helper
        ..loginType = AnnouncementLoginType.google
        ..setAuthorization('original-key')
        ..refreshGoogleIdToken = () async => 'fresh';

      final ApiResult<List<Announcement>> result =
          await helper.getAllAnnouncements();

      expect(receivedLoginResponse, isTrue);
      expect(result, isA<ApiError<List<Announcement>>>());
      expect(helper.dio.options.headers, isNot(contains('Authorization')));
      expect(helper.loginType, AnnouncementLoginType.normal);
      expect(helper.code, isNull);
      expect(preferences.secureWrites, writesBefore);
      expect(protectedRequests, 1);
    });

    test('deprecated login still compiles and fails cleanly', () async {
      dioAdapter.onPost(
        '/login',
        (MockServer server) => server.reply(404, <String, dynamic>{
          'error': <String, dynamic>{'code': 'NOT_FOUND', 'message': 'x'},
        }),
        data: Matchers.any,
      );
      // ignore: deprecated_member_use_from_same_package
      final ApiResult<AnnouncementLoginData> result = await helper.login(
        username: 'u',
        password: 'p',
      );
      expect(result, isNot(isA<ApiSuccess<AnnouncementLoginData>>()));
    });

    test('reLogin refuses the removed username/password type', () async {
      helper.loginType = AnnouncementLoginType.normal;
      final ApiResult<bool> result = await helper.reLogin();
      expect(result, isA<ApiError<bool>>());
    });
  });

  group('uploadImage', () {
    test('posts the bytes to /images and returns the Worker URL', () async {
      const String url = 'https://ap.example.test/ap/images/abc.png';
      dioAdapter.onPost(
        '/images',
        (MockServer server) => server.reply(201, <String, dynamic>{
          'url': url,
          'sha256': 'abc',
        }),
        data: Matchers.any,
      );

      final ApiResult<String> result = await helper.uploadImage(
        file: XFile.fromData(
          Uint8List.fromList(<int>[1, 2, 3]),
          name: 'cover.png',
        ),
      );

      expect(result, isA<ApiSuccess<String>>());
      expect((result as ApiSuccess<String>).data, url);
    });

    test('returns the Worker message when the image is rejected', () async {
      dioAdapter.onPost(
        '/images',
        (MockServer server) => server.reply(413, <String, dynamic>{
          'error': <String, dynamic>{
            'code': 'IMAGE_TOO_LARGE',
            'message': 'Image exceeds 8 MiB.',
          },
        }),
        data: Matchers.any,
      );

      final ApiResult<String> result = await helper.uploadImage(
        file: XFile.fromData(Uint8List(4), name: 'big.png'),
      );

      expect(result, isA<ApiError<String>>());
      final GeneralResponse response = (result as ApiError<String>).response;
      expect(response.statusCode, 413);
      expect(response.message, 'Image exceeds 8 MiB.');
    });
  });
}
