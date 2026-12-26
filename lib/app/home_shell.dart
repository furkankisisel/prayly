import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../features/game/presentation/game_page.dart';
import '../features/mosques/presentation/mosques_page.dart';
import '../features/prayer_times/presentation/controllers/prayer_times_controller.dart';
import '../features/prayer_tracker/presentation/controllers/tracker_controller.dart';
import '../features/prayer_tracker/presentation/pages/tracker_page.dart';
import '../features/qibla/presentation/pages/qibla_page.dart';
import '../features/today/today_page.dart';
import '../shared/l10n_ext.dart';

enum AppTab { today, tracker, mosques, qibla, level }

/// Selected tab, plus the day the tracker should open on.
class HomeTab extends ChangeNotifier {
  AppTab current = AppTab.today;
  DateTime? trackerDay;

  void go(AppTab tab, {DateTime? day}) {
    current = tab;
    trackerDay = day;
    notifyListeners();
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final _opened = {AppTab.today};
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    context.read<PrayerTimesController>().start();
    _lifecycle = AppLifecycleListener(
      onResume: () => context.read<TrackerController>().reload(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Widget _page(AppTab t, AppTab current) => switch (t) {
    AppTab.today => const TodayPage(),
    AppTab.tracker => const TrackerPage(),
    AppTab.mosques => const MosquesPage(),
    // The compass keeps a sensor running, so it only exists while visible.
    AppTab.qibla =>
      current == AppTab.qibla ? const QiblaPage() : const SizedBox.shrink(),
    AppTab.level => const GamePage(),
  };

  @override
  Widget build(BuildContext context) {
    final tab = context.watch<HomeTab>();
    final l10n = context.l10n;
    _opened.add(tab.current);
    return PopScope(
      canPop: tab.current == AppTab.today,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) tab.go(AppTab.today);
      },
      child: Scaffold(
        // For pages that start with the plain page colour. Without it they keep
        // the status bar icons of the sky seen last; ScenePage sets its own.
        body: AnnotatedRegion<SystemUiOverlayStyle>(
          value: Theme.of(context).brightness == Brightness.dark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark,
          child: IndexedStack(
            index: tab.current.index,
            children: [
              for (final t in AppTab.values)
                TickerMode(
                  enabled: t == tab.current,
                  child: _opened.contains(t)
                      ? _page(t, tab.current)
                      : const SizedBox.shrink(),
                ),
            ],
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab.current.index,
          onDestinationSelected: (i) => tab.go(AppTab.values[i]),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.wb_twilight_outlined),
              selectedIcon: const Icon(Icons.wb_twilight),
              label: l10n.navToday,
            ),
            NavigationDestination(
              icon: const Icon(Icons.task_alt),
              label: l10n.navigationTracker,
            ),
            NavigationDestination(
              icon: const Icon(Icons.mosque_outlined),
              selectedIcon: const Icon(Icons.mosque),
              label: l10n.navMosques,
            ),
            NavigationDestination(
              icon: const Icon(Icons.explore_outlined),
              selectedIcon: const Icon(Icons.explore),
              label: l10n.navigationQibla,
            ),
            NavigationDestination(
              icon: const Icon(Icons.auto_awesome_outlined),
              selectedIcon: const Icon(Icons.auto_awesome),
              label: l10n.navLevel,
            ),
          ],
        ),
      ),
    );
  }
}
