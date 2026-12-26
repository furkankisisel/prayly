import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'sky_phase.dart';

/// A scrolling page whose sky reaches behind the status bar. Once the sky has
/// scrolled away, the bar gets the page colour so the clock stays readable.
class ScenePage extends StatefulWidget {
  final SkyPhase phase;

  /// The scene comes first.
  final List<Widget> children;
  const ScenePage({super.key, required this.phase, required this.children});

  @override
  State<ScenePage> createState() => _ScenePageState();
}

class _ScenePageState extends State<ScenePage> {
  bool _covered = false;

  bool _onScroll(ScrollNotification n) {
    if (n.metrics.axis == Axis.vertical && n.depth == 0) {
      final covered = n.metrics.pixels > MediaQuery.sizeOf(context).width * .55;
      if (covered != _covered) setState(() => _covered = covered);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lightIcons = _covered
        ? theme.brightness == Brightness.dark
        : widget.phase.darkSky;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: lightIcons
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Stack(
        children: [
          NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: ListView(
              padding: EdgeInsets.zero,
              children: widget.children,
            ),
          ),
          if (_covered)
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: MediaQuery.paddingOf(context).top,
              child: ColoredBox(color: theme.colorScheme.surface),
            ),
        ],
      ),
    );
  }
}
