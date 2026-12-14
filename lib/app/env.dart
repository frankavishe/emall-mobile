/// Build environment, selected with `--dart-define=ENV=dev|staging|prod`
/// (research R7). `--dart-define=API_BASE_URL=...` overrides the base URL,
/// e.g. a LAN IP when running on a physical phone.
enum Env {
  dev,
  staging,
  prod;

  static const String _raw = String.fromEnvironment('ENV', defaultValue: 'dev');
  static const String _baseUrlOverride = String.fromEnvironment('API_BASE_URL');
  static const String _webBaseUrl = String.fromEnvironment('WEB_BASE_URL');

  /// The public website, used in share links (002 research R11). Set with
  /// `--dart-define=WEB_BASE_URL=...`; defaults to `https://mangimall.com`
  /// in every environment. No trailing slash.
  static String get webBaseUrl {
    final raw = _webBaseUrl.isEmpty ? 'https://mangimall.com' : _webBaseUrl;
    return raw.endsWith('/') ? raw.substring(0, raw.length - 1) : raw;
  }

  /// The environment this build was compiled for. Unknown values fall back
  /// to [Env.dev].
  static final Env current = Env.values.firstWhere(
    (e) => e.name == _raw.toLowerCase(),
    orElse: () => Env.dev,
  );

  static bool get isDev => current == Env.dev;

  /// API base URL with a trailing slash; request paths have none.
  static String get apiBaseUrl {
    if (_baseUrlOverride.isNotEmpty) {
      return _baseUrlOverride.endsWith('/')
          ? _baseUrlOverride
          : '$_baseUrlOverride/';
    }
    return switch (current) {
      Env.dev => 'http://10.0.2.2:8000/api/',
      // TODO(confirm): staging host
      Env.staging => 'https://staging-api.mangimall.com/api/',
      Env.prod => 'https://api.mangimall.com/api/',
    };
  }
}
