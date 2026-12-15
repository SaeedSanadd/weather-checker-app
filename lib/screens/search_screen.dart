import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models/place.dart';
import '../services/geocoding_service.dart';

/// Search for a city by name. Pops with the chosen [Place].
class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.geocoding,
    this.debounce = const Duration(milliseconds: 400),
  });

  final GeocodingService geocoding;

  /// Pause after typing before searching, to avoid a request per keystroke.
  final Duration debounce;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

enum _Status { idle, loading, results, empty, failed }

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounceTimer;
  int _requestId = 0;
  _Status _status = _Status.idle;
  List<Place> _results = const [];

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String query) {
    _debounceTimer?.cancel();
    setState(() {}); // update the clear button
    if (query.trim().length < 2) {
      _requestId++; // drop any search still in flight
      setState(() {
        _status = _Status.idle;
        _results = const [];
      });
      return;
    }
    _debounceTimer = Timer(widget.debounce, () => _search(query));
  }

  Future<void> _search(String query) async {
    final requestId = ++_requestId;
    final language = Localizations.localeOf(context).languageCode;
    setState(() => _status = _Status.loading);
    try {
      final results = await widget.geocoding.search(query, languageCode: language);
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _results = results;
        _status = results.isEmpty ? _Status.empty : _Status.results;
      });
    } catch (_) {
      if (!mounted || requestId != _requestId) return;
      setState(() => _status = _Status.failed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: l10n.searchHint,
            border: InputBorder.none,
          ),
          onChanged: _onChanged,
          onSubmitted: (q) {
            _debounceTimer?.cancel();
            if (q.trim().length >= 2) _search(q);
          },
        ),
        actions: [
          if (_controller.text.isNotEmpty)
            IconButton(
              tooltip: l10n.clearSearch,
              icon: const Icon(Icons.close),
              onPressed: () {
                _controller.clear();
                _onChanged('');
              },
            ),
        ],
        bottom: _status == _Status.loading
            ? const PreferredSize(
                preferredSize: Size.fromHeight(2),
                child: LinearProgressIndicator(minHeight: 2),
              )
            : null,
      ),
      // While a new search loads, earlier results stay visible.
      body: switch (_status) {
        _Status.idle => _Message(icon: Icons.search, text: l10n.searchPrompt),
        _Status.loading when _results.isEmpty =>
          _Message(icon: Icons.search, text: l10n.searchPrompt),
        _Status.empty => _Message(icon: Icons.location_off, text: l10n.searchNoResults),
        _Status.failed => _Message(icon: Icons.wifi_off, text: l10n.searchFailed),
        _ => ListView.separated(
            itemCount: _results.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final place = _results[i];
              return ListTile(
                leading: const Icon(Icons.location_city),
                title: Text(place.label),
                subtitle: place.detail.isEmpty ? null : Text(place.detail),
                onTap: () => Navigator.pop(context, place),
              );
            },
          ),
      },
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
