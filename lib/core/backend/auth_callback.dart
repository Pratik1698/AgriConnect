/// The deep link that Supabase email links (confirmation and password reset)
/// return to.
///
/// It must also be listed under Authentication > URL Configuration >
/// Redirect URLs in the Supabase dashboard, or Supabase refuses to use it.
abstract final class AuthCallback {
  static const String scheme = 'in.teamkrushimitra.agriconnect';
  static const String host = 'auth-callback';

  /// The full redirect URL sent with sign-up and password-reset requests.
  static const String url = '$scheme://$host';

  /// Parameters that would hand the app a ready-made session. The app only
  /// uses the PKCE flow, so a link carrying any of these was not created by
  /// one of our requests and must be ignored: otherwise a malicious link
  /// could sign the phone into someone else's account ("login CSRF").
  static const Set<String> _sessionParameters = {
    'access_token',
    'refresh_token',
    'provider_token',
    'provider_refresh_token',
  };

  static const Set<String> _errorParameters = {
    'error',
    'error_code',
    'error_description',
  };

  /// Whether [uri] is an auth callback the app should hand to Supabase.
  ///
  /// Accepted: the exact callback address with either a PKCE `code` (in the
  /// query) or an error report. A `code` can only be exchanged together
  /// with the secret verifier stored on this phone, so a code from someone
  /// else's request fails. Everything else is ignored.
  static bool matches(Uri uri) {
    if (uri.scheme != scheme ||
        uri.host != host ||
        uri.userInfo.isNotEmpty ||
        uri.hasPort ||
        (uri.path.isNotEmpty && uri.path != '/')) {
      return false;
    }

    final query = _parameters(uri.hasQuery ? uri.query : '');
    final fragment = _parameters(uri.hasFragment ? uri.fragment : '');
    if (query == null || fragment == null) return false;

    final all = {...query, ...fragment};
    if (all.any(_sessionParameters.contains)) return false;

    final hasCode = query.contains('code');
    final hasError = all.any(_errorParameters.contains);
    return hasCode || hasError;
  }

  /// Parameter names in a query or fragment, or null if it is malformed.
  static Set<String>? _parameters(String component) {
    if (component.isEmpty) return const {};
    try {
      return Uri.splitQueryString(component).keys.toSet();
    } on FormatException {
      return null;
    } on ArgumentError {
      return null;
    }
  }
}
