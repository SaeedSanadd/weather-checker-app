import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models/place.dart';
import '../models/weather_report.dart';
import '../services/geocoding_service.dart';
import '../services/location_service.dart';
import '../services/weather_cache.dart';
import '../services/weather_service.dart';
import '../state/app_settings.dart';
import '../utils/format.dart';
import '../widgets/current_weather_view.dart';
import '../widgets/forecast_card.dart';
import '../widgets/hourly_forecast_strip.dart';
import '../widgets/locations_sheet.dart';
import '../widgets/settings_sheet.dart';
import '../widgets/status_views.dart';
import '../widgets/weather_details_row.dart';
import '../widgets/weather_visuals.dart';
import 'search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.settings,
    required this.weatherService,
    required this.locationProvider,
    required this.geocoding,
    required this.cache,
  });

  final AppSettings settings;
  final WeatherService weatherService;
  final LocationProvider locationProvider;
  final GeocodingService geocoding;
  final WeatherCache cache;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final _refreshKey = GlobalKey<RefreshIndicatorState>();

  WeatherReport? _report;
  Object? _error;
  bool _loading = true;
  bool _findingLocation = true;

  /// Set when we send the user to system settings, so we retry on return.
  bool _retryOnResume = false;

  /// Increments per load; results of superseded loads are dropped.
  int _requestId = 0;

  /// The location the screen's state belongs to (null = current location).
  Place? _shownPlace;

  /// Language of the last load, so place names follow language changes.
  String? _languageCode;

  AppSettings get _settings => widget.settings;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _settings.addListener(_onSettingsChanged);
    _shownPlace = _settings.selected;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = Localizations.localeOf(context).languageCode;
    if (language == _languageCode) return;
    final isFirstLoad = _languageCode == null;
    _languageCode = language;
    // First time: show cached data at once, then fetch. On a language
    // change: fetch again so place names come back in the new language.
    scheduleMicrotask(() => _load(switching: isFirstLoad));
  }

  @override
  void dispose() {
    _settings.removeListener(_onSettingsChanged);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _retryOnResume) {
      _retryOnResume = false;
      _refresh();
    }
  }

  void _onSettingsChanged() {
    if (_settings.selected != _shownPlace) {
      _shownPlace = _settings.selected;
      _load(switching: true);
    }
  }

  Future<void> _refresh() async {
    if (_loading) return;
    await _load();
  }

  /// Loads weather for [_shownPlace]. With [switching], the previous
  /// location's data is dropped and the cached report for this one (if any)
  /// is shown while fresh data loads.
  Future<void> _load({bool switching = false}) async {
    final requestId = ++_requestId;
    final place = _shownPlace;
    bool isCurrent() => mounted && requestId == _requestId;

    setState(() {
      if (switching) {
        _report = null;
        _error = null;
      }
      _loading = true;
      _findingLocation = place == null;
    });

    if (switching) {
      final cached = await widget.cache.load(place);
      if (!isCurrent()) return;
      if (cached != null) setState(() => _report = cached);
    }

    try {
      final coordinates = place == null
          ? await widget.locationProvider.currentLocation()
          : Coordinates(place.latitude, place.longitude);
      if (!isCurrent()) return;
      if (place == null) setState(() => _findingLocation = false);

      final report = await widget.weatherService.fetchReport(
        latitude: coordinates.latitude,
        longitude: coordinates.longitude,
        placeName: place?.label,
        languageCode: _languageCode ?? 'en',
      );
      if (!isCurrent()) return;
      setState(() {
        _report = report;
        _error = null;
        _loading = false;
      });
      unawaited(widget.cache.save(place, report));
    } catch (error) {
      if (!isCurrent()) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  void _onRefreshPressed() {
    // Route through the RefreshIndicator when it exists so the user sees
    // the same spinner as for pull-to-refresh.
    final indicator = _refreshKey.currentState;
    if (indicator != null) {
      indicator.show();
    } else {
      _refresh();
    }
  }

  Future<void> _openSettingsFor(LocationIssue issue) async {
    final opened = await widget.locationProvider.openSettingsFor(issue);
    if (opened) _retryOnResume = true;
  }

  Future<void> _openSearch() async {
    final place = await Navigator.push<Place>(
      context,
      MaterialPageRoute(
        builder: (_) => SearchScreen(geocoding: widget.geocoding),
      ),
    );
    if (place == null || !mounted) return;
    _settings.addPlace(place);
    _settings.select(place);
  }

  Future<void> _openLocations() async {
    final before = _settings.places;
    final result = await showLocationsSheet(context, _settings);
    // Forget cached weather for cities removed in the sheet (and not undone).
    for (final place in before.where((p) => !_settings.places.contains(p))) {
      unawaited(widget.cache.remove(place));
    }
    if (!mounted) return;
    switch (result) {
      case SelectLocation(:final place):
        _settings.select(place);
      case AddCity():
        await _openSearch();
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final report = _report;
    final gradient = weatherGradient(report?.current.condition);
    final place = _shownPlace;
    final reportName = report?.current.locationName ?? '';
    final title = place?.label ??
        (reportName.isNotEmpty
            ? reportName
            : (report == null ? l10n.currentLocation : l10n.yourLocation));

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: gradient.last,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        foregroundColor: Colors.white,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        titleSpacing: 8,
        title: Tooltip(
          message: l10n.chooseLocation,
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: _openLocations,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(place == null ? Icons.my_location : Icons.location_on, size: 20),
                  const SizedBox(width: 6),
                  Flexible(child: Text(title, overflow: TextOverflow.ellipsis)),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
        ),
        actions: [
          IconButton(
            tooltip: l10n.searchCity,
            icon: const Icon(Icons.search),
            onPressed: _openSearch,
          ),
          IconButton(
            tooltip: l10n.refresh,
            icon: const Icon(Icons.refresh),
            onPressed: _loading ? null : _onRefreshPressed,
          ),
          IconButton(
            tooltip: l10n.settings,
            icon: const Icon(Icons.tune),
            onPressed: () => showSettingsSheet(context, _settings),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 600),
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: gradient,
          ),
        ),
        child: SafeArea(child: _buildBody(context, l10n, report)),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppLocalizations l10n,
    WeatherReport? report,
  ) {
    if (report == null) {
      if (_loading) {
        return LoadingView(
          message: _findingLocation ? l10n.findingLocation : l10n.fetchingWeather,
        );
      }
      return _buildErrorView(l10n, _error ?? StateError('no data'));
    }

    final format = WeatherFormat.of(context, _settings.units);
    final error = _error;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Keep content readable on tablets, desktop and web.
        const maxContentWidth = 560.0;
        final side = math.max(16.0, (constraints.maxWidth - maxContentWidth) / 2);

        return RefreshIndicator(
          key: _refreshKey,
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(side, 8, side, 24),
            children: [
              if (error != null) ...[
                StaleDataBanner(
                  message: '${l10n.staleData} ${_describeError(l10n, error).message}',
                ),
                const SizedBox(height: 16),
              ],
              CurrentWeatherView(weather: report.current, format: format),
              const SizedBox(height: 28),
              WeatherDetailsRow(weather: report.current, format: format),
              if (report.hourly.isNotEmpty) ...[
                const SizedBox(height: 16),
                HourlyForecastStrip(
                  hours: report.hourly,
                  localNow: report.localNow,
                  format: format,
                ),
              ],
              const SizedBox(height: 16),
              ForecastCard(
                days: report.forecast,
                today: report.localToday,
                format: format,
              ),
              const SizedBox(height: 20),
              Text(
                l10n.updatedFooter(
                  _updatedTime(context, format.locale, report.fetchedAt),
                  widget.weatherService.attribution,
                ),
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: Colors.white70),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildErrorView(AppLocalizations l10n, Object error) {
    final info = _describeError(l10n, error);
    final canRetry = !(error is WeatherApiException &&
        error.kind == WeatherErrorKind.missingApiKey);
    const outlined = BorderSide(color: Colors.white70);

    return ErrorView(
      icon: info.icon,
      title: info.title,
      message: info.message,
      actions: [
        if (error is LocationException && error.fixableInSettings && !kIsWeb)
          OutlinedButton.icon(
            onPressed: () => _openSettingsFor(error.issue),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: outlined,
            ),
            icon: const Icon(Icons.settings),
            label: Text(l10n.openSettings),
          ),
        if (error is LocationException)
          OutlinedButton.icon(
            onPressed: _openSearch,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: outlined,
            ),
            icon: const Icon(Icons.search),
            label: Text(l10n.searchCity),
          ),
        if (canRetry)
          FilledButton.icon(
            onPressed: _refresh,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF0D47A1),
            ),
            icon: const Icon(Icons.refresh),
            label: Text(l10n.tryAgain),
          ),
      ],
    );
  }

  static ({IconData icon, String title, String message}) _describeError(
    AppLocalizations l10n,
    Object error,
  ) {
    ({IconData icon, String title, String message}) location(String message) =>
        (icon: Icons.location_off, title: l10n.locationNeededTitle, message: message);
    ({IconData icon, String title, String message}) loadFailed(String message) =>
        (icon: Icons.cloud_off, title: l10n.loadFailedTitle, message: message);

    return switch (error) {
      LocationException(issue: LocationIssue.serviceDisabled) =>
        location(l10n.locationServiceOff),
      LocationException(issue: LocationIssue.permissionDenied) =>
        location(l10n.locationDenied),
      LocationException(issue: LocationIssue.permissionDeniedForever) =>
        location(l10n.locationBlocked),
      LocationException() => location(l10n.locationUnavailable),
      WeatherApiException(kind: WeatherErrorKind.missingApiKey) =>
        (icon: Icons.key, title: l10n.apiKeyNeededTitle, message: l10n.missingApiKey),
      WeatherApiException(kind: WeatherErrorKind.invalidApiKey) =>
        (icon: Icons.key_off, title: l10n.apiKeyRejectedTitle, message: l10n.invalidApiKey),
      WeatherApiException(kind: WeatherErrorKind.network) =>
        (icon: Icons.wifi_off, title: l10n.noConnectionTitle, message: l10n.networkError),
      WeatherApiException(kind: WeatherErrorKind.timeout) =>
        (icon: Icons.wifi_off, title: l10n.noConnectionTitle, message: l10n.timeoutError),
      WeatherApiException(kind: WeatherErrorKind.rateLimited) =>
        loadFailed(l10n.rateLimited),
      WeatherApiException(kind: WeatherErrorKind.server, :final statusCode) =>
        loadFailed(l10n.serverError(statusCode ?? 0)),
      WeatherApiException(kind: WeatherErrorKind.badResponse) =>
        loadFailed(l10n.badResponse),
      _ => (
          icon: Icons.error_outline,
          title: l10n.unexpectedTitle,
          message: l10n.unexpectedError,
        ),
    };
  }

  /// "10:42 AM", or "Dec 14, 10:42 AM" when the data is from another day.
  static String _updatedTime(BuildContext context, String locale, DateTime fetchedAt) {
    final local = fetchedAt.toLocal();
    final time = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(local),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    final now = DateTime.now();
    final sameDay =
        local.year == now.year && local.month == now.month && local.day == now.day;
    return sameDay ? time : '${westernDigits(DateFormat.MMMd(locale)).format(local)}, $time';
  }
}
