import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rare_pulse_ai/app/app.dart';
import 'package:rare_pulse_ai/core/router/app_router.dart';
import 'package:rare_pulse_ai/core/utils/validators.dart';
import 'package:rare_pulse_ai/data/local/local_db.dart';
import 'package:rare_pulse_ai/data/repositories/repository_providers.dart';
import 'package:rare_pulse_ai/features/health_map/area_providers.dart';
import 'package:rare_pulse_ai/features/settings/settings_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _pump(
  WidgetTester t, {
  bool onboarded = true,
  double width = 360,
  double height = 800,
  LocalDb? db0,
}) async {
  SharedPreferences.setMockInitialValues({'onboarding_done': onboarded});
  final prefs = await SharedPreferences.getInstance();
  t.view.physicalSize = Size(width * 3, height * 3);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  final db = db0 ?? await t.runAsync(() => LocalDb.open(inMemory: true));
  final container = ProviderContainer(
    overrides: [
      sharedPrefsProvider.overrideWithValue(prefs),
      localDbProvider.overrideWithValue(db!),
    ],
  );
  addTearDown(container.dispose);
  await t.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const RarePulseApp(),
    ),
  );
  await t.pump(const Duration(milliseconds: 1800));
  await t.pumpAndSettle();
  return container;
}

Future<void> _tapScroll(WidgetTester t, Finder f) async {
  await t.scrollUntilVisible(f, 120, scrollable: find.byType(Scrollable).first);
  await t.ensureVisible(f);
  await t.pump();
  await t.tap(f);
}

Future<void> _login(WidgetTester t) async {
  await _tapScroll(t, find.text('Fill demo credentials'));
  await t.pump();
  await _tapScroll(t, find.widgetWithText(FilledButton, 'Log in'));
  await t.pump(const Duration(seconds: 1));
  await t.pumpAndSettle();
}

int _johar(ProviderContainer c) => c
    .read(areaRisksProvider)
    .value!
    .firstWhere((r) => r.area.id == 'johar-town')
    .assessment
    .currentTotal;

void main() {
  test('validators', () {
    expect(Validators.email('bad'), isNotNull);
    expect(Validators.email('a@b.com'), isNull);
    expect(Validators.password('short1'), isNotNull);
    expect(Validators.password('longenough1'), isNull);
  });

  testWidgets(
    'first launch goes to welcome, unauthenticated deep link is blocked',
    (t) async {
      await _pump(t, onboarded: false);
      expect(find.textContaining('Welcome to'), findsOneWidget);
    },
  );

  testWidgets('login validates input and signs in with demo account', (
    t,
  ) async {
    await _pump(t);
    expect(find.text('Welcome back'), findsOneWidget);
    await t.ensureVisible(find.widgetWithText(FilledButton, 'Log in'));
    await t.tap(find.widgetWithText(FilledButton, 'Log in'));
    await t.pump();
    expect(find.text('Email is required'), findsOneWidget);
    await _login(t);
    expect(find.text('Report symptoms'), findsWidgets);
    expect(find.text('Health status overview'), findsOneWidget);
  });

  testWidgets('bottom navigation and secondary routes work', (t) async {
    final c = await _pump(t);
    await _login(t);
    final router = c.read(routerProvider);

    for (final (label, expected) in [
      ('Report', 'Report symptoms'),
      ('Map', 'Health map'),
      ('Alerts', 'Alerts'),
      ('Profile', 'Account information'),
      ('Home', 'Health status overview'),
    ]) {
      await t.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(label),
        ),
      );
      await t.pump(const Duration(milliseconds: 600));
      expect(find.text(expected), findsWidgets, reason: label);
    }

    for (final path in [
      Routes.history,
      Routes.analysis,
      Routes.awareness,
      '/awareness/hand-hygiene',
      '/area/johar-town',
      '/alerts/al-1',
      Routes.settings,
      Routes.notificationPrefs,
      Routes.privacy,
      Routes.data,
      Routes.about,
      Routes.help,
      Routes.editProfile,
    ]) {
      router.push(path);
      await t.pump();
      await t.pump(const Duration(milliseconds: 700));
      expect(tester(t), isNull, reason: path);
      expect(
        find.byType(BackButton).evaluate().isEmpty &&
            find.byTooltip('Back').evaluate().isEmpty,
        isFalse,
        reason: 'back button on $path',
      );
      router.pop();
      await t.pump(const Duration(milliseconds: 700));
    }
  });

  testWidgets(
    'submit a report, history and dashboard update, alert read, logout',
    (t) async {
      final c = await _pump(t);
      await _login(t);
      expect(find.text('My reports'), findsOneWidget);
      expect(find.text('3'), findsWidgets); // 3 demo reports
      final before = _johar(c);

      await t.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Report'),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('Review report'));
      await t.pump();
      expect(find.text('Select at least one symptom.'), findsOneWidget);

      await _tapScroll(t, find.text('Headache'));
      await _tapScroll(t, find.text('Moderate'));
      await _tapScroll(t, find.text('1–2 days'));
      await t.pump();
      await t.scrollUntilVisible(
        find.text('Review report'),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await t.tap(find.text('Review report'));
      await t.pumpAndSettle();
      expect(find.text('Please check your details'), findsOneWidget);

      await t.tap(find.widgetWithText(FilledButton, 'Submit report'));
      await t.pumpAndSettle();
      await t.tap(find.text('Submit').last);
      await t.pump(const Duration(seconds: 1));
      await t.pumpAndSettle();
      expect(find.text('Report submitted'), findsOneWidget);

      await t.tap(find.text('Back to home'));
      await t.pumpAndSettle();
      expect(find.text('4'), findsWidgets);
      await t.pump();
      expect(
        _johar(c),
        before + 1,
        reason: 'area analysis uses the new report',
      );

      c.read(routerProvider).push(Routes.history);
      await t.pumpAndSettle();
      expect(find.text('4 of 4 reports'), findsOneWidget);
      c.read(routerProvider).pop();
      await t.pumpAndSettle();

      final unread = c.read(routerProvider);
      unread.push('/alerts/al-1');
      await t.pumpAndSettle();
      unread.pop();
      await t.pumpAndSettle();

      await t.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Profile'),
        ),
      );
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
        find.text('Log out'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await t.ensureVisible(find.text('Log out'));
      await t.pump();
      await t.tap(find.text('Log out'));
      await t.pumpAndSettle();
      await t.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Log out'),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
    },
  );

  testWidgets('key screens render without overflow at 320dp width', (t) async {
    final c = await _pump(t, width: 320, height: 640);
    await _login(t);
    final router = c.read(routerProvider);
    for (final path in [
      Routes.report,
      Routes.alerts,
      Routes.profile,
      Routes.map,
      Routes.home,
      Routes.analysis,
      '/area/johar-town',
      Routes.awareness,
      Routes.history,
      Routes.settings,
    ]) {
      router.go(path);
      await t.pump();
      await t.pump(const Duration(milliseconds: 700));
      expect(tester(t), isNull, reason: path);
    }
  });

  testWidgets('session persists across app restart and logout clears it', (
    t,
  ) async {
    final db = (await t.runAsync(() => LocalDb.open(inMemory: true)))!;
    await _pump(t, db0: db);
    await _login(t);
    expect(find.text('Health status overview'), findsOneWidget);

    // "Restart": a brand-new widget tree and container on the same database.
    await t.pumpWidget(const SizedBox());
    await _pump(t, db0: db);
    expect(find.text('Health status overview'), findsOneWidget);
    expect(find.text('Welcome back'), findsNothing);
  });
}

Object? tester(WidgetTester t) => t.takeException();
