import 'dart:async';

import 'package:ap_common_core/injector.dart';
import 'package:ap_common_flutter_ui/ap_common_flutter_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_helpers.dart';

class _Preferences extends MockPreferenceUtil {
  Completer<void>? writeGate;
  String? rejectedKey;

  @override
  Future<void> setString(String key, String data) async {
    if (key == rejectedKey) throw StateError('Write failed');
    if (writeGate != null) await writeGate!.future;
    await super.setString(key, data);
  }
}

class _Notifications extends Fake implements NotificationUtil {
  final Set<int> pending = <int>{11, 22, 33, 99};
  final List<int> cancelledIds = <int>[];
  Completer<void>? cancelGate;
  bool fail = false;

  @override
  bool get isSupport => true;

  Future<void> _beforeCancel() async {
    if (cancelGate != null) await cancelGate!.future;
    if (fail) throw StateError('Platform cancellation failed');
  }

  @override
  Future<void> cancelNotify({required int id}) async {
    await _beforeCancel();
    cancelledIds.add(id);
    pending.remove(id);
  }

  @override
  Future<void> cancelAll() async {
    await _beforeCancel();
    pending.clear();
  }
}

void main() {
  late _Preferences prefs;
  late _Notifications notifications;
  late MockUiUtil ui;
  const String current = '1151';
  const String older = '1142';
  const CourseNotify first = CourseNotify(
    id: 11,
    weekday: 1,
    startTime: '08:00',
    title: 'Biology',
  );
  const CourseNotify second = CourseNotify(
    id: 22,
    weekday: 2,
    startTime: '10:00',
    title: 'Calculus',
  );

  Future<void> openSettings(WidgetTester tester, {String? tag}) async {
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          home: Scaffold(
            body: Column(
              children: <Widget>[
                CheckCourseNotifyItem(tag: tag),
                ClearAllNotifyItem(tag: tag),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openList(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.notifications_outlined));
    await tester.pumpAndSettle();
  }

  Future<void> select(WidgetTester tester, String title) async {
    await openList(tester);
    await tester.tap(find.textContaining(title));
    await tester.pumpAndSettle();
  }

  Future<void> clear(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.notifications_off_outlined));
    await tester.pumpAndSettle();
  }

  setUp(() async {
    injector.clearAll();
    prefs = _Preferences();
    notifications = _Notifications();
    ui = MockUiUtil();
    injector.registerSingleton<PreferenceUtil>(() => prefs);
    injector.registerSingleton<NotificationUtil>(() => notifications);
    injector.registerSingleton<UiUtil>(() => ui);
    await prefs.setString(ApConstants.currentSemesterCode, current);
    await const CourseNotifyData(
      tag: current,
      lastId: 28,
      data: <CourseNotify>[first, second],
    ).save();
    await CourseNotifyData(
      tag: older,
      lastId: 40,
      data: <CourseNotify>[first.copyWith(id: 33)],
    ).save();
  });

  test(
    'older JSON loads with defaults and saves to its original key',
    () async {
      const String key = 'ap_common.course_notify_data_legacy';
      await prefs.setString(
        key,
        '{"data":[{"id":7,"weekday":3,"startTime":"09:00"}]}',
      );
      final CourseNotifyData old = CourseNotifyData.load('legacy');
      expect(old.data.single.id, 7);
      expect(old.version, 2);
      expect(old.lastId, 1);
      final CourseNotifyData empty = old.copyWith(data: const <CourseNotify>[]);
      await empty.save();
      expect(CourseNotifyData.load('legacy'), empty);
      expect(old.data.single.id, 7);
      expect(
        CourseNotifyData.savedTags,
        unorderedEquals(<String>[current, older, 'legacy']),
      );
    },
  );

  testWidgets(
    'single cancellation saves the selected ID and survives reopening',
    (WidgetTester tester) async {
      await openSettings(tester);
      final CourseNotifyData before = CourseNotifyData.loadCurrent();
      await select(tester, 'Biology');

      expect(before.data, <CourseNotify>[first, second]);
      expect(
        CourseNotifyData.loadCurrent(),
        before.copyWith(data: <CourseNotify>[second]),
      );
      expect(notifications.pending, <int>{22, 33, 99});
      expect(CourseNotifyData.load(older).data.single.id, 33);
      await tester.pumpWidget(const SizedBox());
      await openSettings(tester);
      await openList(tester);
      expect(find.textContaining('Biology'), findsNothing);
      expect(find.textContaining('Calculus'), findsOneWidget);
    },
  );

  testWidgets(
    'global cancel clears old semesters and untracked schedules on repeat',
    (WidgetTester tester) async {
      await openSettings(tester, tag: older);
      await clear(tester);
      await clear(tester);

      expect(notifications.pending, isEmpty);
      expect(
        CourseNotifyData.loadCurrent(),
        const CourseNotifyData(tag: current, lastId: 28),
      );
      expect(
        CourseNotifyData.load(older),
        const CourseNotifyData(tag: older, lastId: 40),
      );
      await tester.pumpWidget(const SizedBox());
      await openSettings(tester);
      await openList(tester);
      expect(find.byType(SimpleOptionDialog), findsNothing);
      expect(
        ui.lastToastMessage,
        tester.element(find.byType(CheckCourseNotifyItem)).ap.courseNotifyEmpty,
      );
    },
  );

  for (final bool all in <bool>[false, true]) {
    testWidgets('platform failure keeps settings and allows retry (all=$all)', (
      WidgetTester tester,
    ) async {
      await openSettings(tester, tag: older);
      final CourseNotifyData before = CourseNotifyData.load(older);
      notifications.fail = true;
      Future<void> action() => all ? clear(tester) : select(tester, 'Biology');
      await action();

      final BuildContext context = tester.element(
        find.byType(CheckCourseNotifyItem),
      );
      expect(ui.lastToastMessage, context.ap.courseNotifyError);
      expect(CourseNotifyData.load(older), before);
      expect(notifications.pending, <int>{11, 22, 33, 99});
      notifications.fail = false;
      await action();
      expect(CourseNotifyData.load(older).data, isEmpty);
      expect(notifications.pending, all ? isEmpty : <int>{11, 22, 99});
      expect(ui.lastToastMessage, context.ap.cancelNotifySuccess);
    });
  }

  testWidgets(
    'repeated selections during cancellation do not restore stale rows',
    (WidgetTester tester) async {
      await openSettings(tester);
      notifications.cancelGate = Completer<void>();
      await select(tester, 'Biology');
      await select(tester, 'Biology');
      await select(tester, 'Calculus');
      expect(ui.lastToastMessage, isNull);
      expect(CourseNotifyData.loadCurrent().data, hasLength(2));
      notifications.cancelGate!.complete();
      await tester.pumpAndSettle();
      expect(CourseNotifyData.loadCurrent().data, isEmpty);
      expect(notifications.pending, <int>{33, 99});
      expect(notifications.cancelledIds, <int>[11, 22]);
    },
  );

  testWidgets('success waits for saving and a failed write can be retried', (
    WidgetTester tester,
  ) async {
    await openSettings(tester);
    prefs.writeGate = Completer<void>();
    await select(tester, 'Biology');
    expect(notifications.pending, <int>{22, 33, 99});
    expect(ui.lastToastMessage, isNull);
    prefs.writeGate!.completeError(StateError('write failed'));
    await tester.pumpAndSettle();

    final BuildContext context = tester.element(
      find.byType(CheckCourseNotifyItem),
    );
    expect(ui.lastToastMessage, context.ap.courseNotifyError);
    expect(CourseNotifyData.loadCurrent().data, <CourseNotify>[first, second]);
    prefs.writeGate = null;
    await select(tester, 'Biology');
    expect(CourseNotifyData.loadCurrent().data, <CourseNotify>[second]);
    expect(ui.lastToastMessage, context.ap.cancelNotifySuccess);
  });

  testWidgets('global cancel can finish after a partial save',
      (WidgetTester tester) async {
    await openSettings(tester, tag: current);
    prefs.rejectedKey = 'ap_common.course_notify_data_$older';
    await clear(tester);
    final BuildContext context =
        tester.element(find.byType(ClearAllNotifyItem));
    expect(ui.lastToastMessage, context.ap.courseNotifyError);
    expect(notifications.pending, isEmpty);
    expect(CourseNotifyData.loadCurrent().data, isEmpty);
    expect(CourseNotifyData.load(older).data.single.id, 33);

    prefs.rejectedKey = null;
    await clear(tester);
    expect(CourseNotifyData.load(older).data, isEmpty);
    expect(ui.lastToastMessage, context.ap.cancelNotifySuccess);
  });

  testWidgets('finishes storage after settings is closed during cancellation', (
    WidgetTester tester,
  ) async {
    await openSettings(tester);
    notifications.cancelGate = Completer<void>();
    await clear(tester);
    await tester.pumpWidget(const SizedBox());
    notifications.cancelGate!.complete();
    await tester.pumpAndSettle();
    expect(CourseNotifyData.loadCurrent().data, isEmpty);
    expect(notifications.pending, isEmpty);
    expect(ui.lastToastMessage, isNull);
  });
}
