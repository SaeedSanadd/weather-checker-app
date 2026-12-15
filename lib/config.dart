/// OpenWeather API key, injected at build time so it never lives in source.
///
/// Either:
///   flutter run --dart-define-from-file=env.json
/// or:
///   flutter run --dart-define=OPENWEATHER_API_KEY=your_key
const String openWeatherApiKey = String.fromEnvironment('OPENWEATHER_API_KEY');
