import 'package:agriconnect/app/app_routes.dart';
import 'package:agriconnect/core/formatting/formatters.dart';
import 'package:agriconnect/features/account/domain/account.dart';
import 'package:agriconnect/features/auth/domain/auth_status.dart';
import 'package:agriconnect/features/discovery/domain/service_category.dart';
import 'package:agriconnect/features/location/data/selected_location_store.dart';
import 'package:agriconnect/features/location/domain/selected_location.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_repositories.dart';
import '../../helpers/pump_localized.dart';

const _signedIn = SignedIn(
  userId: 'user-1',
  email: 'a.very.long.email.address.for.testing@example.com',
);

final _savedSangli = {
  SelectedLocationStore.storageKey: SelectedLocationStore.encode(
    SelectedLocation(districtCode: 'sangli'),
  ),
};

FakeAccountRepository _account() => FakeAccountRepository(
  displayName: 'रमेश बाळासाहेब पाटील-देशमुख',
  district: District.kolhapur,
  preferredLanguage: AppLanguage.mr,
  roles: {AppRole.farmer},
);

final String _drone = AppRoutes.category(ServiceCategory.droneSpraying);

/// Each case starts the app and optionally navigates further.
final _cases =
    <
      String,
      ({
        AuthStatus auth,
        Map<String, String> saved,
        bool demo,
        Future<void> Function(WidgetTester tester)? then,
      })
    >{
      'farmer home, no location': (
        auth: const SignedOut(),
        saved: const {},
        demo: false,
        then: null,
      ),
      'farmer home, saved location': (
        auth: const SignedOut(),
        saved: _savedSangli,
        demo: false,
        then: null,
      ),
      'signed-in home with profile suggestion': (
        auth: _signedIn,
        saved: const {},
        demo: false,
        then: null,
      ),
      'location picker with a choice': (
        auth: const SignedOut(),
        saved: _savedSangli,
        demo: false,
        then: (tester) => _go(tester, AppRoutes.browseLocation),
      ),
      'demo listings': (
        auth: const SignedOut(),
        saved: _savedSangli,
        demo: true,
        then: (tester) => _go(tester, _drone),
      ),
      'filters sheet': (
        auth: const SignedOut(),
        saved: _savedSangli,
        demo: true,
        then: (tester) async {
          await _go(tester, _drone);
          await _scrollTo(tester, find.byIcon(Icons.tune_rounded));
          await tapVisible(tester, find.byIcon(Icons.tune_rounded));
        },
      ),
      'no services yet': (
        auth: const SignedOut(),
        saved: const {},
        demo: false,
        then: (tester) => _go(tester, _drone),
      ),
      'no matches': (
        auth: const SignedOut(),
        saved: _savedSangli,
        demo: true,
        then: (tester) async {
          await _go(tester, _drone);
          await _scrollTo(tester, find.byType(TextField));
          await tester.enterText(find.byType(TextField), 'zzzz');
          await tester.pumpAndSettle();
        },
      ),
      'demo details': (
        auth: const SignedOut(),
        saved: const {},
        demo: true,
        then: (tester) => _go(
          tester,
          AppRoutes.service(
            ServiceCategory.machineryRental,
            'demo-rotavator-rental-2',
          ),
        ),
      ),
      'details not found': (
        auth: const SignedOut(),
        saved: const {},
        demo: false,
        then: (tester) => _go(
          tester,
          AppRoutes.service(ServiceCategory.consultants, 'missing'),
        ),
      ),
    };

Future<void> _go(WidgetTester tester, String location) async {
  GoRouter.of(tester.element(find.byType(Scaffold).first)).go(location);
  await tester.pumpAndSettle();
}

/// The demo notice is tall at 200% text, so later list items may not be
/// built until the list is scrolled.
Future<void> _scrollTo(WidgetTester tester, Finder finder) => tester
    .scrollUntilVisible(finder, 100, scrollable: find.byType(Scrollable).first);

void main() {
  setUpAll(configureWesternDigits);

  for (final locale in const [Locale('en', 'IN'), Locale('mr', 'IN')]) {
    group('small phone, 200% text, ${locale.languageCode}:', () {
      for (final MapEntry(key: name, value: setup) in _cases.entries) {
        testWidgets(name, (tester) async {
          useSmallPhoneScreen(tester);
          await startTestApp(
            tester,
            auth: FakeAuthRepository(initial: setup.auth),
            accounts: _account(),
            phoneLocale: locale,
            textScale: 2.0,
            savedPreferences: {'agriconnect.locale': locale.languageCode},
            savedSecure: setup.saved,
            demoCatalog: setup.demo,
          );
          await setup.then?.call(tester);
          expect(tester.takeException(), isNull);
        });
      }
    });
  }
}
