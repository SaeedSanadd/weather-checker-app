/// Display units. Data is always fetched in metric and converted on screen.
enum Units {
  /// °C and km/h.
  metric,

  /// °F and mph.
  imperial;

  /// Fahrenheit for the few regions that use it, Celsius everywhere else.
  static Units forCountry(String? countryCode) =>
      const {'US', 'LR', 'BS', 'BZ', 'KY', 'PW'}.contains(countryCode)
          ? imperial
          : metric;
}
