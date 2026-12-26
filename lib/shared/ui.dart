import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../features/prayer_tracker/data/prayer_tracker_storage.dart';
import 'l10n_ext.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: color ?? scheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const SectionTitle(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 24, 4, 10),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(text, style: Theme.of(context).textTheme.titleLarge),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// A short message with an icon: why something is missing and what to do.
class Notice extends StatelessWidget {
  final IconData icon;
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool warm;
  const Notice({
    super.key,
    required this.icon,
    required this.text,
    this.actionLabel,
    this.onAction,
    this.warm = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = warm ? scheme.onSecondaryContainer : scheme.onSurface;
    return AppCard(
      color: warm ? scheme.secondaryContainer : null,
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Row(
        children: [
          Icon(icon, size: 22, color: fg),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: fg),
                  ),
                  if (actionLabel != null)
                    TextButton(
                      onPressed: onAction,
                      style: TextButton.styleFrom(
                        foregroundColor: fg,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                      child: Text(
                        actionLabel!,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The accent for filled shapes. On light pages the accent is dark enough for
/// text, which looks muddy as a fill, so fills are one step brighter.
Color barColor(BuildContext context) {
  final scheme = Theme.of(context).colorScheme;
  if (scheme.brightness == Brightness.dark) return scheme.secondary;
  final c = HSLColor.fromColor(scheme.secondary);
  return c.withLightness((c.lightness + .09).clamp(0, 1)).toColor();
}

/// Segmented, pixel-stepped progress bar.
class PixelBar extends StatelessWidget {
  final double value;
  final int segments;
  final Color? color;
  final double height;
  const PixelBar({
    super.key,
    required this.value,
    this.segments = 20,
    this.color,
    this.height = 10,
  });

  @override
  Widget build(BuildContext context) {
    final on = color ?? barColor(context);
    final off = PrayerColors.of(context).empty;
    final filled = value <= 0
        ? 0
        : (value * segments).floor().clamp(1, segments);
    return Semantics(
      value: '${(value * 100).round()}%',
      child: Row(
        children: [
          for (var i = 0; i < segments; i++)
            Expanded(
              child: Container(
                height: height,
                margin: EdgeInsets.only(right: i == segments - 1 ? 0 : 2),
                color: i < filled ? on : off,
              ),
            ),
        ],
      ),
    );
  }
}

({Color color, IconData icon, String label}) statusLook(
  BuildContext context,
  PrayerStatus s,
) {
  final c = PrayerColors.of(context);
  final l10n = context.l10n;
  return switch (s) {
    PrayerStatus.none => (
      color: Theme.of(context).colorScheme.onSurfaceVariant,
      icon: Icons.add,
      label: l10n.logAction,
    ),
    PrayerStatus.kilindi => (
      color: c.onTime,
      icon: Icons.check,
      label: l10n.statusPrayed,
    ),
    PrayerStatus.cemaat => (
      color: c.congregation,
      icon: Icons.groups,
      label: l10n.statusCongregation,
    ),
    PrayerStatus.kaza => (
      color: c.qada,
      icon: Icons.history,
      label: l10n.statusMakeup,
    ),
  };
}

/// Compact pill: shows a prayer's status and opens the log sheet.
class StatusPill extends StatelessWidget {
  final PrayerStatus status;
  final VoidCallback? onTap;
  final Color? onColor;
  const StatusPill({super.key, required this.status, this.onTap, this.onColor});

  @override
  Widget build(BuildContext context) {
    final look = statusLook(context, status);
    final logged = status != PrayerStatus.none;
    final fg = onColor ?? look.color;
    return TextButton.icon(
      onPressed: onTap,
      icon: Icon(look.icon, size: 18),
      label: Text(look.label),
      style: TextButton.styleFrom(
        foregroundColor: fg,
        minimumSize: const Size(48, 44),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        textStyle: Theme.of(
          context,
        ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        backgroundColor: logged ? fg.withValues(alpha: .13) : null,
        side: logged ? null : BorderSide(color: fg.withValues(alpha: .4)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

void showMessage(BuildContext context, String text, {Widget? leading}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: leading == null
            ? Text(text)
            : Row(
                children: [
                  leading,
                  const SizedBox(width: 12),
                  Expanded(child: Text(text)),
                ],
              ),
      ),
    );
}
