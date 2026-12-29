import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:indus_pulse/app.dart';
import 'package:indus_pulse/data/barrage.dart';
import 'package:indus_pulse/data/river_repository.dart';
import 'package:indus_pulse/data/weather_repository.dart';
import 'package:indus_pulse/l10n/strings.dart';
import 'package:indus_pulse/screens/barrage_screen.dart';
import 'package:indus_pulse/state/app_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final forecast = File('test/data/open_meteo_guddu.json').readAsStringSync();

  setUpAll(() async {
    // Real fonts, so text takes the same room here as on a phone.
    for (final (family, file) in const [
      ('Newsreader', 'Newsreader'),
      ('InstrumentSans', 'InstrumentSans'),
      ('NotoNaskhArabic', 'NotoNaskhArabic'),
    ]) {
      final bytes = File('assets/fonts/$file.ttf').readAsBytesSync();
      final loader = FontLoader(family)
        ..addFont(Future.value(ByteData.sublistView(bytes)));
      await loader.load();
    }
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<AppState> open(
    WidgetTester tester, {
    Size size = const Size(402, 874),
    double text = 1,
    bool online = true,
  }) async {
    tester.view
      ..physicalSize = size * 2
      ..devicePixelRatio = 2
      // The iPhone SE has a plain status bar and no home bar.
      ..padding = size.height < 700
          ? const FakeViewPadding(top: 40)
          : const FakeViewPadding(top: 118, bottom: 68);
    tester.platformDispatcher
      ..textScaleFactorTestValue = text
      // Water, rain and pulses never settle unless motion is reduced.
      ..accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    final state = AppState(
      weatherSource: WeatherRepository(
        client: MockClient(
          (_) async => online
              ? http.Response(forecast, 200)
              : throw const SocketException('offline'),
        ),
      ),
    );
    await tester.pumpWidget(IndusPulseApp(state: state));
    await tester.runAsync(state.start);
    await tester.pumpAndSettle();
    return state;
  }

  // An overflow anywhere fails these tests on its own.
  for (final size in const [Size(375, 667), Size(402, 874), Size(440, 956)]) {
    for (final text in const [1.0, 1.4]) {
      testWidgets('every screen fits ${size.width.round()} wide, text x$text', (
        tester,
      ) async {
        final state = await open(tester, size: size, text: text);
        for (final language in AppLanguage.values) {
          await tester.runAsync(() => state.setLanguage(language));
          for (final mode in SampleMode.values) {
            await tester.runAsync(() => state.showSample(mode));
            for (var tab = 0; tab < 4; tab++) {
              state.openTab(tab);
              await tester.pumpAndSettle();
              expect(
                tester.takeException(),
                isNull,
                reason: '${language.name} ${mode.name} tab $tab',
              );
            }
            final context = tester.element(find.byType(Scaffold).first);
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const BarrageScreen(barrage: Barrage.kotri),
              ),
            );
            await tester.pumpAndSettle();
            expect(
              tester.takeException(),
              isNull,
              reason: '${language.name} ${mode.name} details',
            );
            Navigator.of(context).pop();
            await tester.pumpAndSettle();
          }
        }
      });
    }
  }

  testWidgets('the menu stays at the bottom', (tester) async {
    await open(tester);
    expect(tester.getTopLeft(find.text('Alerts')).dy, greaterThan(760));
  });

  for (final (height, text) in const [
    (667.0, 1.0),
    (667.0, 1.4),
    (874.0, 1.0),
    (874.0, 1.4),
  ]) {
    testWidgets('Home text and card do not touch, $height high, text x$text', (
      tester,
    ) async {
      final state = await open(tester, size: Size(375, height), text: text);
      for (final language in AppLanguage.values) {
        await tester.runAsync(() => state.setLanguage(language));
        for (final mode in SampleMode.values) {
          await tester.runAsync(() => state.showSample(mode));
          await tester.pumpAndSettle();
          final flow = tester.getRect(find.byKey(const ValueKey('flow')));
          final card = tester.getRect(find.byKey(const ValueKey('info')));
          expect(
            flow.bottom,
            lessThan(card.top - 8),
            reason: '${language.name} ${mode.name}',
          );
        }
      }
    });
  }

  testWidgets('choosing a barrage changes the reading', (tester) async {
    await open(tester);
    expect(find.text('4.12'), findsOneWidget);
    expect(find.text('Medium flood'), findsOneWidget);
    await tester.tap(find.text('Kotri'));
    await tester.pumpAndSettle();
    expect(find.text('1.48'), findsOneWidget);
    expect(find.text('Normal flow'), findsOneWidget);
  });

  testWidgets('See details opens the chosen barrage', (tester) async {
    await open(tester);
    await tester.tap(find.text('Sukkur'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('See details'));
    await tester.pumpAndSettle();
    expect(find.text('Official flood limits at Sukkur'), findsOneWidget);
    expect(find.text('Up 1.16 lakh cusecs in 6 days'), findsOneWidget);
  });

  testWidgets('the sample sheet can show a missing reading', (tester) async {
    await open(tester);
    await tester.tap(find.text('Sample data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('A missing reading'));
    // The sample file loads outside the test's own clock.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    expect(find.text('No reading'), findsOneWidget);
    expect(find.text('Normal flow'), findsNothing);
    expect(find.text('This does not mean the river is safe.'), findsOneWidget);
  });

  testWidgets('offline with nothing saved offers to try again', (tester) async {
    final state = await open(tester, online: false);
    state.openTab(2);
    await tester.pumpAndSettle();
    expect(find.text('The weather could not load.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('Urdu turns the layout around and is remembered', (tester) async {
    await open(tester);
    await tester.tap(find.text('اردو'));
    await tester.pumpAndSettle();
    expect(find.text('درمیانے درجے کا سیلاب'), findsOneWidget);
    expect(tester.getCenter(find.text('گدو')).dx, greaterThan(250));
    final store = await SharedPreferences.getInstance();
    expect(store.getString('language'), 'ur');
  });
}
