import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'weather_service.dart';

/// GETs [uri] and decodes a JSON object, turning every failure into a
/// [WeatherApiException] with a message fit to show the user.
Future<Map<String, dynamic>> getJson(
  http.Client client,
  Uri uri, {
  required Duration timeout,
}) async {
  final http.Response response;
  try {
    response = await client.get(uri).timeout(timeout);
  } on TimeoutException {
    throw const WeatherApiException(
      WeatherErrorKind.timeout,
      'The weather service took too long to respond. Please try again.',
    );
  } on http.ClientException {
    throw const WeatherApiException(
      WeatherErrorKind.network,
      "Couldn't reach the weather service. Check your internet connection.",
    );
  }

  switch (response.statusCode) {
    case 200:
      break;
    case 401:
      throw const WeatherApiException(
        WeatherErrorKind.invalidApiKey,
        'The weather service rejected the API key. New OpenWeather keys can '
        'take up to a couple of hours to activate.',
      );
    case 429:
      throw const WeatherApiException(
        WeatherErrorKind.rateLimited,
        'Too many requests to the weather service. Wait a minute and try '
        'again.',
      );
    default:
      throw WeatherApiException(
        WeatherErrorKind.server,
        'The weather service returned an error (HTTP ${response.statusCode}).',
        statusCode: response.statusCode,
      );
  }

  return parseResponse(
    () => jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
  );
}

/// Runs [parse], turning malformed JSON or unexpected shapes into a
/// friendly [WeatherErrorKind.badResponse] error.
T parseResponse<T>(T Function() parse) {
  try {
    return parse();
  } on FormatException {
    throw _badResponse;
  } on TypeError {
    throw _badResponse;
  }
}

const _badResponse = WeatherApiException(
  WeatherErrorKind.badResponse,
  'The weather service sent an unexpected response.',
);
