import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models/units.dart';
import '../state/app_settings.dart';

/// Units (°C / °F) and language (device / English / Arabic).
Future<void> showSettingsSheet(BuildContext context, AppSettings settings) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => ListenableBuilder(
      listenable: settings,
      builder: (context, _) => _SettingsSheet(settings: settings),
    ),
  );
}

class _SettingsSheet extends StatelessWidget {
  const _SettingsSheet({required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    Widget section(String title, Widget control) => Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              SizedBox(width: double.infinity, child: control),
            ],
          ),
        );

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 8),
            child: Text(l10n.settings, style: theme.textTheme.titleLarge),
          ),
          section(
            l10n.units,
            SegmentedButton<Units>(
              segments: [
                ButtonSegment(
                  value: Units.metric,
                  // Left-to-right so Arabic shows "°C", not "C°".
                  label: const Text('°C', textDirection: TextDirection.ltr),
                  tooltip: l10n.celsius,
                ),
                ButtonSegment(
                  value: Units.imperial,
                  label: const Text('°F', textDirection: TextDirection.ltr),
                  tooltip: l10n.fahrenheit,
                ),
              ],
              selected: {settings.units},
              showSelectedIcon: false,
              onSelectionChanged: (s) => settings.setUnits(s.first),
            ),
          ),
          section(
            l10n.language,
            SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'device', label: Text(l10n.languageSystem)),
                const ButtonSegment(value: 'en', label: Text('English')),
                const ButtonSegment(value: 'ar', label: Text('العربية')),
              ],
              selected: {settings.languageCode ?? 'device'},
              showSelectedIcon: false,
              onSelectionChanged: (s) =>
                  settings.setLanguage(s.first == 'device' ? null : s.first),
            ),
          ),
        ],
      ),
    );
  }
}
