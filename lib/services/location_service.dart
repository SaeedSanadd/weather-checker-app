import 'dart:async';

import 'package:geolocator/geolocator.dart';

class Coordinates {
  const Coordinates(this.latitude, this.longitude);

  final double latitude;
  final double longitude;
}

enum LocationIssue { serviceDisabled, permissionDenied, permissionDeniedForever, unavailable }

class LocationException implements Exception {
  const LocationException(this.issue, this.message);

  final LocationIssue issue;
  final String message;

  /// Whether sending the user to a system settings screen can fix this.
  bool get fixableInSettings =>
      issue == LocationIssue.serviceDisabled ||
      issue == LocationIssue.permissionDeniedForever;

  @override
  String toString() => 'LocationException($issue): $message';
}

/// Source of the device's position. Abstracted so tests can supply a fake.
abstract interface class LocationProvider {
  Future<Coordinates> currentLocation();

  /// Opens the system screen that resolves [issue]. Returns false if the
  /// platform cannot open it.
  Future<bool> openSettingsFor(LocationIssue issue);
}

class DeviceLocationProvider implements LocationProvider {
  const DeviceLocationProvider();

  @override
  Future<Coordinates> currentLocation() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationException(
        LocationIssue.serviceDisabled,
        'Location services are turned off. Turn them on to see the weather '
        'where you are.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const LocationException(
        LocationIssue.permissionDenied,
        'Location permission was denied. The app needs your location to show '
        'local weather.',
      );
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationException(
        LocationIssue.permissionDeniedForever,
        'Location permission is blocked. Allow it in the app settings to see '
        'local weather.',
      );
    }

    try {
      // City-level accuracy is plenty for weather and is much faster than GPS.
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 20),
        ),
      );
      return Coordinates(position.latitude, position.longitude);
    } on TimeoutException {
      final lastKnown = await _lastKnownPosition();
      if (lastKnown != null) return lastKnown;
      throw const LocationException(
        LocationIssue.unavailable,
        "Couldn't get a location fix in time. Move somewhere with better "
        'signal and try again.',
      );
    } on LocationServiceDisabledException {
      throw const LocationException(
        LocationIssue.serviceDisabled,
        'Location services were turned off. Turn them on and try again.',
      );
    }
  }

  Future<Coordinates?> _lastKnownPosition() async {
    try {
      final p = await Geolocator.getLastKnownPosition();
      return p == null ? null : Coordinates(p.latitude, p.longitude);
    } catch (_) {
      return null; // Not supported on every platform (e.g. web).
    }
  }

  @override
  Future<bool> openSettingsFor(LocationIssue issue) async {
    try {
      return issue == LocationIssue.serviceDisabled
          ? await Geolocator.openLocationSettings()
          : await Geolocator.openAppSettings();
    } catch (_) {
      return false;
    }
  }
}
