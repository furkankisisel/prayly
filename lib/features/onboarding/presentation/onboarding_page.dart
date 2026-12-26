import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../app/profile_controller.dart';
import '../../../core/theme/app_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/l10n_ext.dart';
import '../../../shared/sky/pixel_sky.dart';
import '../../../shared/sky/sky_phase.dart';
import '../../today/place_sheet.dart';

/// Three short steps: hello and language, place, name. The mosque in the
/// background gains a part and two lights with every step.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  static const _phases = [SkyPhase.night, SkyPhase.dawn, SkyPhase.morning];
  int _step = 0;
  final _name = TextEditingController();

  @override
  void initState() {
    super.initState();
    _name.text = context.read<ProfileController>().name ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _next() {
    if (_step < 2) {
      setState(() => _step++);
      return;
    }
    context.read<ProfileController>()
      ..setName(_name.text)
      ..finishOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final phase = _phases[_step];
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;

    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step--);
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: phase.darkSky
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        child: Scaffold(
          body: Column(
            children: [
              Expanded(
                flex: keyboard ? 2 : (_step == 1 ? 5 : 8),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  child: PixelSky(
                    key: ValueKey(_step),
                    phase: phase,
                    celestial: [.75, .12, .3][_step],
                    moon: _step < 2,
                    stage: _step * 2 + 1,
                    lit: [for (var i = 0; i < 5; i++) i < _step * 2 + 1],
                    child: SafeArea(
                      bottom: false,
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 24),
                          child: Text(
                            'Prayly',
                            style: AppTheme.pixel(size: 46, color: phase.ink),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 6,
                child: SafeArea(
                  top: false,
                  child: switch (_step) {
                    0 => _pad(_welcome(context)),
                    1 => _place(context),
                    _ => _pad([
                      Text(l10n.onbNameTitle, style: text.headlineSmall),
                      const SizedBox(height: 8),
                      Text(l10n.onbNameBody, style: text.bodyLarge),
                      const SizedBox(height: 20),
                      TextField(
                        controller: _name,
                        maxLength: 30,
                        textCapitalization: TextCapitalization.words,
                        decoration: InputDecoration(labelText: l10n.nameLabel),
                        onSubmitted: (_) => _next(),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _next,
                        child: Text(l10n.onbStart),
                      ),
                    ]),
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pad(List<Widget> children) => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );

  List<Widget> _welcome(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final settings = context.watch<AppController>();
    return [
      Text(l10n.onbWelcomeTitle, style: text.headlineSmall),
      const SizedBox(height: 8),
      Text(l10n.onbWelcomeBody, style: text.bodyLarge),
      const SizedBox(height: 20),
      SegmentedButton<AppLanguage>(
        segments: [
          for (final v in const [AppLanguage.turkish, AppLanguage.english])
            ButtonSegment(value: v, label: Text(v.displayName)),
        ],
        selected: {
          settings.language == AppLanguage.turkish
              ? AppLanguage.turkish
              : AppLanguage.english,
        },
        onSelectionChanged: (s) => settings.setLanguage(s.first),
      ),
      const SizedBox(height: 20),
      FilledButton(onPressed: _next, child: Text(l10n.continueLabel)),
    ];
  }

  Widget _place(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
          child: Text(l10n.onbPlaceTitle, style: text.headlineSmall),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Text(l10n.onbPlaceBody, style: text.bodyLarge),
        ),
        Expanded(child: PlacePicker(onDone: _next)),
      ],
    );
  }
}
