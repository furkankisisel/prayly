import 'dart:convert';
import 'dart:ui' show PictureRecorder;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:prayly/app/app.dart';
import 'package:prayly/app/home_shell.dart';
import 'package:prayly/app/profile_controller.dart';
import 'package:prayly/core/theme/app_controller.dart';
import 'package:prayly/core/theme/app_palette.dart';
import 'package:prayly/features/onboarding/presentation/onboarding_page.dart';
import 'package:prayly/features/prayer_times/domain/entities/prayer_place.dart';
import 'package:prayly/shared/sky/pixel_sky.dart';
import 'package:prayly/shared/sky/scene_colors.dart';
import 'package:prayly/shared/sky/sky_phase.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> pumpApp(
  WidgetTester tester, {
  bool onboarded = true,
  Size size = const Size(360, 740),
  double textScale = 1,
}) async {
  SharedPreferences.setMockInitialValues({
    'onboarding_name_chosen_v1': onboarded,
    'prayer_place_v2': jsonEncode(PrayerPlace.istanbul.toJson()),
  });
  await initializeDateFormatting();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final settings = await AppController.create();
  final profile = await ProfileController.load();
  await tester.pumpWidget(PraylyApp(settings: settings, profile: profile));
  await tester.pump(const Duration(seconds: 1));
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

Future<void> close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 30));
}

/// The default test font is far wider than the real one.
Future<void> loadFonts() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final manifest =
      jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final family in manifest) {
    final loader = FontLoader(family['family'] as String);
    for (final f in family['fonts'] as List) {
      loader.addFont(rootBundle.load(f['asset'] as String));
    }
    await loader.load();
  }
}

void main() {
  setUpAll(loadFonts);

  test('the sky can be painted before the window has a size', () {
    for (final size in const [Size.zero, Size(400, 1)]) {
      final canvas = Canvas(PictureRecorder());
      PixelSkyPainter(
        phase: SkyPhase.night,
        colors: SceneColors.of(SkyPhase.night, AppPalette.kandil),
        celestial: .5,
        moon: true,
        stage: 3,
        lit: const [true, false, false, false, false],
        ghostNext: false,
      ).paint(canvas, size);
    }
  });

  testWidgets('first start shows onboarding and finishing it is remembered', (
    tester,
  ) async {
    await pumpApp(tester, onboarded: false);
    expect(find.byType(OnboardingPage), findsOneWidget);
    final context = tester.element(find.byType(OnboardingPage));
    await context.read<ProfileController>().finishOnboarding();
    await settle(tester);
    expect(find.byType(HomeShell), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('onboarding_name_chosen_v1'), isTrue);
    await close(tester);
  });

  testWidgets('a returning user goes straight to the home screen', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.byType(OnboardingPage), findsNothing);
    expect(find.byType(HomeShell), findsOneWidget);
    await close(tester);
  });

  for (final (label, size, scale) in [
    ('normal phone', const Size(390, 844), 1.0),
    ('small phone', const Size(320, 568), 1.0),
    ('large text', const Size(360, 740), 1.6),
  ]) {
    testWidgets('every tab lays out on a $label', (tester) async {
      await pumpApp(tester, size: size, textScale: scale);
      final tabs = tester.element(find.byType(HomeShell)).read<HomeTab>();
      for (final tab in AppTab.values) {
        tabs.go(tab);
        await settle(tester);
        expect(tester.takeException(), isNull, reason: '$tab on $label');
      }
      await close(tester);
    });
  }

  for (final mode in [AppThemeMode.light, AppThemeMode.dark]) {
    testWidgets('the status bar is readable off the sky, ${mode.name}', (
      tester,
    ) async {
      await pumpApp(tester);
      final context = tester.element(find.byType(HomeShell));
      context.read<AppController>().setThemeMode(mode);
      final (wanted, stale) = mode == AppThemeMode.light
          ? (SystemUiOverlayStyle.dark, SystemUiOverlayStyle.light)
          : (SystemUiOverlayStyle.light, SystemUiOverlayStyle.dark);
      for (final tab in [AppTab.tracker, AppTab.mosques, AppTab.qibla]) {
        // What a sky of the opposite brightness leaves behind.
        SystemChrome.setSystemUIOverlayStyle(stale);
        context.read<HomeTab>().go(tab);
        await settle(tester);
        expect(
          SystemChrome.latestStyle?.statusBarIconBrightness,
          wanted.statusBarIconBrightness,
          reason: tab.name,
        );
      }
      await close(tester);
    });
  }
}
