import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models/place.dart';
import '../state/app_settings.dart';

/// What the user picked in the locations sheet.
sealed class LocationsSheetResult {
  const LocationsSheetResult();
}

/// Show [place], or the current location when null.
class SelectLocation extends LocationsSheetResult {
  const SelectLocation(this.place);
  final Place? place;
}

/// Open city search.
class AddCity extends LocationsSheetResult {
  const AddCity();
}

/// Lists "Current location" and saved cities; lets the user switch between
/// them, remove a city, or add a new one.
Future<LocationsSheetResult?> showLocationsSheet(
  BuildContext context,
  AppSettings settings,
) {
  return showModalBottomSheet<LocationsSheetResult>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _LocationsSheet(settings: settings),
  );
}

/// A city just removed in this sheet, kept so it can be put back.
typedef _Removed = ({Place place, int index, bool wasSelected});

class _LocationsSheet extends StatefulWidget {
  const _LocationsSheet({required this.settings});

  final AppSettings settings;

  @override
  State<_LocationsSheet> createState() => _LocationsSheetState();
}

class _LocationsSheetState extends State<_LocationsSheet> {
  /// Shown in the list as "Cairo removed · Undo". A SnackBar would appear
  /// behind this sheet, so the undo lives in the sheet itself.
  _Removed? _removed;

  AppSettings get settings => widget.settings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final selected = settings.selected;
        final places = settings.places;
        final removed = _removed;
        final undoAt = removed == null ? -1 : removed.index.clamp(0, places.length);

        Widget undoTile(_Removed removed) => ListTile(
              leading: const Icon(Icons.delete_outline),
              title: Text(l10n.placeRemoved(removed.place.name)),
              trailing: TextButton(
                onPressed: () => _undo(removed),
                child: Text(l10n.undo),
              ),
            );

        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.7,
            ),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: 8),
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 8),
                  child: Text(l10n.locations, style: theme.textTheme.titleLarge),
                ),
                ListTile(
                  leading: const Icon(Icons.my_location),
                  title: Text(l10n.currentLocation),
                  trailing: selected == null ? const Icon(Icons.check) : null,
                  selected: selected == null,
                  onTap: () => Navigator.pop(context, const SelectLocation(null)),
                ),
                for (final (i, place) in places.indexed) ...[
                  if (i == undoAt) undoTile(removed!),
                  ListTile(
                    leading: const Icon(Icons.location_city),
                    title: Text(place.label),
                    subtitle: place.detail.isEmpty ? null : Text(place.detail),
                    selected: place == selected,
                    onTap: () => Navigator.pop(context, SelectLocation(place)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (place == selected) const Icon(Icons.check),
                        IconButton(
                          tooltip: l10n.removePlace(place.name),
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _remove(place),
                        ),
                      ],
                    ),
                  ),
                ],
                if (removed != null && undoAt == places.length) undoTile(removed),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.add_location_alt),
                  title: Text(l10n.addCity),
                  onTap: () => Navigator.pop(context, const AddCity()),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _remove(Place place) {
    final wasSelected = settings.selected == place;
    final index = settings.removePlace(place);
    if (index < 0) return;
    setState(() => _removed = (place: place, index: index, wasSelected: wasSelected));
  }

  void _undo(_Removed removed) {
    setState(() => _removed = null);
    settings.addPlace(removed.place, index: removed.index);
    if (removed.wasSelected) settings.select(removed.place);
  }
}
