import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_controller.dart';
import '../core/theme/app_theme.dart';
import '../features/companion/presentation/companion_controller.dart';
import '../features/mosques/presentation/mosques_controller.dart';
import '../features/onboarding/presentation/onboarding_page.dart';
import '../features/prayer_times/presentation/controllers/prayer_times_controller.dart';
import '../features/prayer_tracker/presentation/controllers/tracker_controller.dart';
import '../gen_l10n/app_localizations.dart';
import 'home_shell.dart';
import 'profile_controller.dart';

/// The controllers live above [MaterialApp] so that pushed pages and bottom
/// sheets see the same state as the tabs.
class PraylyApp extends StatelessWidget {
  final AppController settings;
  final ProfileController profile;
  const PraylyApp({super.key, required this.settings, required this.profile});

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: settings),
      ChangeNotifierProvider.value(value: profile),
      ChangeNotifierProvider(create: (_) => PrayerTimesController()),
      ChangeNotifierProvider(create: (_) => TrackerController()..load()),
      ChangeNotifierProvider(create: (_) => MosquesController()),
      ChangeNotifierProvider(create: (_) => CompanionController()..load()),
      ChangeNotifierProvider(create: (_) => HomeTab()),
    ],
    child: Consumer<AppController>(
      builder: (context, settings, _) {
        context.read<PrayerTimesController>().setLocale(settings.locale);
        return MaterialApp(
          title: 'Prayly',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(settings.palette),
          darkTheme: settings.isAmoled
              ? AppTheme.amoled(settings.palette)
              : AppTheme.dark(settings.palette),
          themeMode: settings.flutterThemeMode,
          locale: settings.locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: [
            for (final l in AppLanguage.values) l.locale,
          ],
          home: Selector<ProfileController, bool>(
            selector: (_, p) => p.onboarded,
            builder: (_, done, _) =>
                done ? const HomeShell() : const OnboardingPage(),
          ),
        );
      },
    ),
  );
}
