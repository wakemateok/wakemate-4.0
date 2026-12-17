import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart' show CupertinoDatePicker;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:my_app/api/taipei_time.dart';
import 'package:my_app/gen_l10n/app_localizations.dart';
import 'package:my_app/screens/UserInputHistoryPage.dart';
import 'package:my_app/screens/WakeTimeLogPage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'hospital_review_widget_test.dart' as qa;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    if (const bool.fromEnvironment('WAKEMATE_CAPTURE_QA')) {
      for (final entry
          in {
            'ReviewQA': 'C:/Windows/Fonts/msjh.ttc',
            'MaterialIcons':
                'C:/src/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
          }.entries) {
        final loader = FontLoader(entry.key);
        loader.addFont(
          File(entry.value).readAsBytes().then(ByteData.sublistView),
        );
        await loader.load();
      }
    }
  });

  setUp(() => SharedPreferences.setMockInitialValues({}));

  const zh = Locale('zh', 'TW');
  final day = DateTime(2026, 12, 17);
  final fields = find.byType(EditableText);

  Future<void> open(
    WidgetTester t,
    Widget page,
    Locale locale,
    double width,
    double scale,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = Size(width, width == 320 ? 640 : 844);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.view.resetPhysicalSize);
    await t.pumpWidget(qa.app(page, locale, scale: scale));
    await t.pumpAndSettle();
  }

  Future<void> press(WidgetTester t, Finder target) async {
    await t.ensureVisible(target);
    await t.pumpAndSettle();
    await t.tap(target);
    await t.pumpAndSettle();
  }

  // The controller can be correct even when the minutes are outside the viewport.
  void expectTimeVisible(WidgetTester t, Finder field, String value) {
    final state = t.state<EditableTextState>(field);
    expect(state.widget.controller.text, value);
    final render = state.renderEditable;
    final boxes = render.getBoxesForSelection(
      TextSelection(baseOffset: value.length - 5, extentOffset: value.length),
    );
    expect(boxes, hasLength(1), reason: value);
    expect(boxes.single.left, greaterThanOrEqualTo(-0.5));
    expect(
      boxes.single.right,
      lessThanOrEqualTo(render.size.width + 0.5),
      reason: value,
    );
    expect(
      boxes.single.bottom,
      lessThanOrEqualTo(render.size.height + 0.5),
      reason: value,
    );
  }

  for (final (locale, width, scale) in [
    (zh, 320.0, 1.5),
    (const Locale('zh'), 320.0, 1.5),
    (const Locale('en'), 320.0, 1.5),
    (const Locale('id'), 320.0, 1.5),
    (zh, 390.0, 1.0),
  ]) {
    testWidgets('wake form shows the minutes at $locale $width x $scale', (
      t,
    ) async {
      await open(
        t,
        TargetWakeTimePage(userId: 'owner', selectedDate: day),
        locale,
        width,
        scale,
      );
      await qa.screenshot(t, 'wake-1233-$locale-$width');
      expectTimeVisible(t, fields.first, '2026-12-17 09:00');
      expectTimeVisible(t, fields.last, '2026-12-17 10:00');
      final l =
          AppLocalizations.of(t.element(find.byType(TargetWakeTimePage)))!;
      if (width == 320) {
        expect(find.widgetWithText(AppBar, l.wakeSlot), findsOneWidget);
      }
      await press(t, find.text(l.addWakeSlot));
      expect(fields, findsNWidgets(4));
      expect(find.text(l.dateTimeHelper), findsOneWidget);
      expectTimeVisible(t, fields.last, '2026-12-17 10:00');
      expect(t.takeException(), isNull);
    });

    testWidgets(
      'wake history edit shows nonzero minutes at $locale $width x $scale',
      (t) async {
        final client = MockClient(
          (r) async => http.Response(
            jsonEncode(
              r.url.path.contains('users_wake')
                  ? [
                    {
                      'id': 12,
                      'user_id': 'owner',
                      'target_start_time': taipeiInputToUtcIso(
                        '2026-12-17 09:05',
                      ),
                      'target_end_time': taipeiInputToUtcIso(
                        '2026-12-17 17:59',
                      ),
                    },
                  ]
                  : [],
            ),
            200,
          ),
        );
        await open(
          t,
          UserInputHistoryPage(
            userId: 'owner',
            selectedDate: day,
            client: client,
          ),
          locale,
          width,
          scale,
        );
        final edit = find.byIcon(Icons.edit_outlined);
        await t.scrollUntilVisible(edit, 180);
        await press(t, edit);
        await qa.screenshot(t, 'wake-history-1233-$locale-$width');
        expectTimeVisible(t, fields.first, '2026-12-17 09:05');
        expectTimeVisible(t, fields.last, '2026-12-17 17:59');
        final l = AppLocalizations.of(t.element(find.byType(AlertDialog)))!;
        expect(find.text(l.dateTimeHelper), findsOneWidget);
        expect(t.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'manual entry and wheel keep the full Taipei minute across midnight',
    (t) async {
      final sent = <String>[];
      final client = MockClient((r) async {
        if (r.method == 'POST') sent.add(r.body);
        return http.Response('{"status":"success","changed":false}', 200);
      });
      await open(
        t,
        TargetWakeTimePage(userId: 'owner', selectedDate: day, client: client),
        zh,
        320,
        1.5,
      );
      await t.enterText(fields.first, '2026-12-17 23:07');
      await t.enterText(fields.last, '2026-12-18 00:00');
      await press(t, find.byIcon(Icons.calendar_month_outlined).last);
      final picker = t.widget<CupertinoDatePicker>(
        find.byType(CupertinoDatePicker),
      );
      expect(picker.initialDateTime, DateTime(2026, 12, 18));
      picker.onDateTimeChanged(DateTime(2026, 12, 18, 0, 35));
      await t.pumpAndSettle();
      await press(t, find.byKey(const ValueKey('picker-done')));
      expectTimeVisible(t, fields.first, '2026-12-17 23:07');
      expectTimeVisible(t, fields.last, '2026-12-18 00:35');
      await press(t, find.byType(ElevatedButton).last);
      final period = jsonDecode(sent.single)['periods'].single;
      expect(period['start'], taipeiInputToUtcIso('2026-12-17 23:07'));
      expect(period['end'], taipeiInputToUtcIso('2026-12-18 00:35'));
      expect(t.takeException(), isNull);
    },
  );
}
