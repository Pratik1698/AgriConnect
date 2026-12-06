import 'package:agriconnect/core/backend/auth_callback.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the callback URL uses the application id as scheme', () {
    expect(AuthCallback.url, 'in.teamkrushimitra.agriconnect://auth-callback');
  });

  test('accepts PKCE codes and error reports on the exact callback', () {
    for (final link in [
      'in.teamkrushimitra.agriconnect://auth-callback?code=abc',
      'in.teamkrushimitra.agriconnect://auth-callback/?code=abc',
      'IN.TEAMKRUSHIMITRA.AGRICONNECT://AUTH-CALLBACK?code=abc',
      'in.teamkrushimitra.agriconnect://auth-callback#error=access_denied',
      'in.teamkrushimitra.agriconnect://auth-callback'
          '?error=access_denied&error_code=otp_expired',
      'in.teamkrushimitra.agriconnect://auth-callback'
          '#error_code=otp_expired&error_description=expired',
    ]) {
      expect(AuthCallback.matches(Uri.parse(link)), isTrue, reason: link);
    }
  });

  test('rejects other addresses', () {
    for (final link in [
      'https://auth-callback?code=abc',
      'https://evil.example/auth-callback?code=abc',
      'in.teamkrushimitra.agriconnect://other?code=abc',
      'in.teamkrushimitra.agriconnect://auth-callback/extra?code=abc',
      'in.teamkrushimitra.agriconnect://user@auth-callback?code=abc',
      'in.teamkrushimitra.agriconnect://auth-callback:8080?code=abc',
      'in.teamkrushimitra.agriconnect.evil://auth-callback?code=abc',
    ]) {
      expect(AuthCallback.matches(Uri.parse(link)), isFalse, reason: link);
    }
  });

  // Regression: a crafted link with ready-made tokens would otherwise sign
  // the phone into the attacker's account (login CSRF).
  test('rejects links that carry session tokens', () {
    for (final link in [
      'in.teamkrushimitra.agriconnect://auth-callback#access_token=x'
          '&refresh_token=y&expires_in=3600&token_type=bearer',
      'in.teamkrushimitra.agriconnect://auth-callback?access_token=x'
          '&refresh_token=y&expires_in=3600&token_type=bearer&type=recovery',
      'in.teamkrushimitra.agriconnect://auth-callback?code=abc'
          '#access_token=x&refresh_token=y',
      'in.teamkrushimitra.agriconnect://auth-callback?error=x&refresh_token=y',
      'in.teamkrushimitra.agriconnect://auth-callback?provider_token=x',
    ]) {
      expect(AuthCallback.matches(Uri.parse(link)), isFalse, reason: link);
    }
  });

  test('rejects links with nothing to process', () {
    for (final link in [
      'in.teamkrushimitra.agriconnect://auth-callback',
      'in.teamkrushimitra.agriconnect://auth-callback?type=recovery',
      // A code in the fragment is not where Supabase PKCE puts it.
      'in.teamkrushimitra.agriconnect://auth-callback#code=abc',
    ]) {
      expect(AuthCallback.matches(Uri.parse(link)), isFalse, reason: link);
    }
  });

  test('rejects malformed parameters', () {
    expect(
      AuthCallback.matches(
        Uri.parse('in.teamkrushimitra.agriconnect://auth-callback?code=%E0%A4'),
      ),
      isFalse,
    );
  });
}
