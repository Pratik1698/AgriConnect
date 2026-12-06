import 'package:agriconnect/core/errors/app_exception.dart';
import 'package:agriconnect/core/formatting/formatters.dart';
import 'package:agriconnect/features/account/domain/account.dart';
import 'package:agriconnect/features/account/presentation/home_screen.dart';
import 'package:agriconnect/features/auth/domain/auth_status.dart';
import 'package:agriconnect/features/auth/presentation/login_screen.dart';
import 'package:agriconnect/features/discovery/application/discovery_providers.dart';
import 'package:agriconnect/features/discovery/domain/service_catalog_repository.dart';
import 'package:agriconnect/features/discovery/domain/service_category.dart';
import 'package:agriconnect/features/discovery/domain/service_listing.dart';
import 'package:agriconnect/features/discovery/presentation/category_card.dart';
import 'package:agriconnect/features/discovery/presentation/farmer_home_screen.dart';
import 'package:agriconnect/features/discovery/presentation/service_details_screen.dart';
import 'package:agriconnect/features/discovery/presentation/service_list_screen.dart';
import 'package:agriconnect/features/discovery/presentation/widgets/demo_badge.dart';
import 'package:agriconnect/features/discovery/presentation/widgets/demo_notice.dart';
import 'package:agriconnect/features/discovery/presentation/widgets/listing_card.dart';
import 'package:agriconnect/features/discovery/presentation/widgets/login_action.dart';
import 'package:agriconnect/features/location/data/selected_location_store.dart';
import 'package:agriconnect/features/location/presentation/location_picker_screen.dart';
import 'package:agriconnect/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/fake_repositories.dart';

const _key = SelectedLocationStore.storageKey;
const _signedIn = SignedIn(userId: 'user-1', email: 'farmer@example.com');

FakeAccountRepository _ready({
  Set<AppRole> roles = const {AppRole.farmer},
  District? district = District.sangli,
}) => FakeAccountRepository(
  displayName: 'Ramesh',
  district: district,
  preferredLanguage: AppLanguage.en,
  roles: {...roles},
);

/// A catalogue that fails, like an unreachable server.
class _FailingCatalog implements ServiceCatalogRepository {
  @override
  bool get isDemo => false;

  @override
  Future<List<ServiceListing>> listings(ServiceCategory category) async =>
      throw const NoConnectionException();

  @override
  Future<ServiceListing?> listing(String id) async =>
      throw const NoConnectionException();
}

Future<String?> _savedLocation() =>
    const FlutterSecureStorage().read(key: _key);

GoRouter _router(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Scaffold).last));

/// A tall screen, so every card of a list is built and can be counted.
/// (Layouts on a small phone are checked in discovery_layout_test.dart.)
void _useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 4800);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);
}

void main() {
  setUpAll(configureWesternDigits);

  final en = lookupAppLocalizations(const Locale('en'));
  final mr = lookupAppLocalizations(const Locale('mr'));

  Future<void> openCategory(WidgetTester tester, String name) =>
      tapVisible(tester, find.widgetWithText(CategoryCard, name));

  Future<void> chooseDistrict(WidgetTester tester, String name) async {
    await tapVisible(tester, find.text(en.locationChoose));
    expect(find.byType(LocationPickerScreen), findsOneWidget);
    await tapVisible(tester, find.text(name));
  }

  Finder searchBox() => find.descendant(
    of: find.byType(ServiceListScreen),
    matching: find.byType(TextField),
  );

  List<String> cardTitles(WidgetTester tester) => tester
      .widgetList<ListingCard>(find.byType(ListingCard))
      .map((card) => card.listing.title.en)
      .toList();

  group('farmer home (signed out)', () {
    testWidgets('opens without login: location, three categories, log in', (
      tester,
    ) async {
      _useTallScreen(tester);
      await startTestApp(
        tester,
        auth: FakeAuthRepository(),
        accounts: FakeAccountRepository(),
      );
      expect(find.byType(FarmerHomeScreen), findsOneWidget);
      expect(find.text(en.locationChoose), findsOneWidget);
      expect(find.byType(CategoryCard), findsNWidgets(3));
      for (final name in [
        en.categoryMachineryRental,
        en.categoryConsultants,
        en.categoryDroneSpraying,
      ]) {
        expect(find.text(name), findsOneWidget);
      }
      expect(find.text(en.browseLogInButton), findsOneWidget);
      // No location suggestion without an account.
      expect(find.text(en.locationSuggestionTitle), findsNothing);
    });

    testWidgets('the login screen leads back to browsing', (tester) async {
      _useTallScreen(tester);
      await startTestApp(
        tester,
        auth: FakeAuthRepository(),
        accounts: FakeAccountRepository(),
      );
      await openLogin(tester);
      expect(find.byType(LoginScreen), findsOneWidget);
      // The phone's back button returns to browsing.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(FarmerHomeScreen), findsOneWidget);

      await openLogin(tester);
      await tapVisible(tester, find.text(en.loginContinueBrowsing));
      expect(find.byType(FarmerHomeScreen), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
    });

    testWidgets('leaving login returns to the screen it was opened from', (
      tester,
    ) async {
      _useTallScreen(tester);
      await startTestApp(
        tester,
        auth: FakeAuthRepository(),
        accounts: FakeAccountRepository(),
        demoCatalog: true,
      );
      await openCategory(tester, en.categoryConsultants);
      await tester.enterText(searchBox(), 'soil');
      await tester.pumpAndSettle();
      await openLogin(tester);
      await tapVisible(tester, find.text(en.loginContinueBrowsing));
      expect(find.byType(ServiceListScreen), findsOneWidget);
      expect(tester.widget<TextField>(searchBox()).controller!.text, 'soil');
      expect(cardTitles(tester), ['Demo soil testing advice 1']);
      // Back from there still reaches the farmer home.
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(FarmerHomeScreen), findsOneWidget);
    });

    testWidgets('Marathi', (tester) async {
      _useTallScreen(tester);
      await startTestApp(
        tester,
        auth: FakeAuthRepository(),
        accounts: FakeAccountRepository(),
        phoneLocale: const Locale('mr', 'IN'),
      );
      expect(find.text(mr.appTagline), findsOneWidget);
      expect(find.text(mr.locationChoose), findsOneWidget);
      expect(find.text(mr.categoryDroneSpraying), findsOneWidget);
      expect(find.text(mr.browseLogInButton), findsOneWidget);
    });
  });

  group('location', () {
    testWidgets('choose, restore after restart, change, clear', (tester) async {
      _useTallScreen(tester);
      await startTestApp(
        tester,
        auth: FakeAuthRepository(),
        accounts: FakeAccountRepository(),
      );
      await tapVisible(tester, find.text(en.locationChoose));
      // The five pilot districts, and the honest notes.
      for (final name in [
        en.districtSangli,
        en.districtKolhapur,
        en.districtSatara,
        en.districtPune,
        en.districtSolapur,
      ]) {
        expect(find.text(name), findsOneWidget);
      }
      expect(find.text(en.locationDistrictsOnly), findsOneWidget);
      expect(find.text(en.locationSavedOnPhone), findsOneWidget);
      expect(find.text(en.locationClear), findsNothing);

      await tapVisible(tester, find.text(en.districtPune));
      expect(find.byType(FarmerHomeScreen), findsOneWidget);
      expect(find.text(en.locationYourDistrict), findsOneWidget);
      expect(find.text(en.districtPune), findsOneWidget);
      expect(await _savedLocation(), '{"v":1,"district":"pune"}');

      // Restart: restored from encrypted storage.
      await startTestApp(
        tester,
        auth: FakeAuthRepository(),
        accounts: FakeAccountRepository(),
        savedSecure: {_key: '{"v":1,"district":"pune"}'},
      );
      expect(find.text(en.districtPune), findsOneWidget);

      // Change.
      await tapVisible(tester, find.text(en.locationChange));
      expect(find.text(en.locationSelected), findsOneWidget);
      await tapVisible(tester, find.text(en.districtSatara));
      expect(find.text(en.districtSatara), findsOneWidget);
      expect(await _savedLocation(), '{"v":1,"district":"satara"}');

      // Clear.
      await tapVisible(tester, find.text(en.locationChange));
      await tapVisible(tester, find.text(en.locationClear));
      expect(find.text(en.locationCleared), findsOneWidget);
      expect(await _savedLocation(), isNull);
      expect(find.text(en.locationClear), findsNothing);
    });

    testWidgets('picker in Marathi uses the approved Marathi names', (
      tester,
    ) async {
      _useTallScreen(tester);
      await startTestApp(
        tester,
        auth: FakeAuthRepository(),
        accounts: FakeAccountRepository(),
        phoneLocale: const Locale('mr', 'IN'),
      );
      await tapVisible(tester, find.text(mr.locationChoose));
      expect(find.text(mr.locationTitle), findsOneWidget);
      expect(find.text(mr.districtKolhapur), findsOneWidget);
      await tapVisible(tester, find.text(mr.districtKolhapur));
      expect(find.text(mr.locationYourDistrict), findsOneWidget);
      expect(find.text(mr.districtKolhapur), findsOneWidget);
    });

    testWidgets('a damaged saved location is discarded', (tester) async {
      _useTallScreen(tester);
      await startTestApp(
        tester,
        auth: FakeAuthRepository(),
        accounts: FakeAccountRepository(),
        savedSecure: {_key: '{"v":1,"district":"nashik"}'},
      );
      expect(find.text(en.locationChoose), findsOneWidget);
      expect(await _savedLocation(), isNull);
    });

    testWidgets('kept after sign-out', (tester) async {
      _useTallScreen(tester);
      final auth = FakeAuthRepository(initial: _signedIn);
      await startTestApp(
        tester,
        auth: auth,
        accounts: _ready(),
        savedSecure: {_key: '{"v":1,"district":"solapur"}'},
      );
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text(en.districtSolapur), findsOneWidget);
      await tapVisible(tester, find.byTooltip(en.accountTitle));
      await tapVisible(tester, find.text(en.signOutButton));
      expect(find.byType(FarmerHomeScreen), findsOneWidget);
      expect(find.text(en.districtSolapur), findsOneWidget);
      expect(await _savedLocation(), '{"v":1,"district":"solapur"}');
    });

    group('profile district suggestion', () {
      testWidgets('offered when nothing is saved; applied only on '
          'confirmation', (tester) async {
        _useTallScreen(tester);
        await startTestApp(
          tester,
          auth: FakeAuthRepository(initial: _signedIn),
          accounts: _ready(district: District.kolhapur),
        );
        expect(find.text(en.locationSuggestionTitle), findsOneWidget);
        expect(find.text(en.locationChoose), findsOneWidget);
        expect(await _savedLocation(), isNull);

        await tapVisible(
          tester,
          find.text(en.locationSuggestionUse(en.districtKolhapur)),
        );
        expect(find.text(en.locationSuggestionTitle), findsNothing);
        expect(find.text(en.locationYourDistrict), findsOneWidget);
        expect(await _savedLocation(), '{"v":1,"district":"kolhapur"}');
      });

      testWidgets('"Choose another" opens the picker', (tester) async {
        _useTallScreen(tester);
        await startTestApp(
          tester,
          auth: FakeAuthRepository(initial: _signedIn),
          accounts: _ready(district: District.kolhapur),
        );
        await tapVisible(tester, find.text(en.locationSuggestionOther));
        expect(find.byType(LocationPickerScreen), findsOneWidget);
      });

      testWidgets('never replaces a saved location', (tester) async {
        _useTallScreen(tester);
        await startTestApp(
          tester,
          auth: FakeAuthRepository(initial: _signedIn),
          accounts: _ready(district: District.kolhapur),
          savedSecure: {_key: '{"v":1,"district":"pune"}'},
        );
        expect(find.text(en.locationSuggestionTitle), findsNothing);
        expect(find.text(en.districtPune), findsOneWidget);
        expect(await _savedLocation(), '{"v":1,"district":"pune"}');
      });

      testWidgets('not offered to a provider-only account browsing', (
        tester,
      ) async {
        _useTallScreen(tester);
        await startTestApp(
          tester,
          auth: FakeAuthRepository(initial: _signedIn),
          accounts: _ready(
            district: District.kolhapur,
            roles: {AppRole.serviceProvider},
          ),
        );
        _router(tester).go('/browse');
        await tester.pumpAndSettle();
        expect(find.byType(FarmerHomeScreen), findsOneWidget);
        expect(find.text(en.locationSuggestionTitle), findsNothing);
        expect(find.text(en.locationChoose), findsOneWidget);
        expect(await _savedLocation(), isNull);
      });
    });
  });

  group('service list', () {
    testWidgets('no demo flag: honest "no services yet", no demo labels', (
      tester,
    ) async {
      _useTallScreen(tester);
      await startTestApp(
        tester,
        auth: FakeAuthRepository(),
        accounts: FakeAccountRepository(),
      );
      await openCategory(tester, en.categoryMachineryRental);
      expect(find.byType(ServiceListScreen), findsOneWidget);
      expect(find.text(en.listNoServicesYet), findsOneWidget);
      expect(find.byType(ListingCard), findsNothing);
      expect(find.byType(DemoNotice), findsNothing);
      expect(find.byType(DemoBadge), findsNothing);
    });

    testWidgets('demo: every card has a demo badge; the list has a notice', (
      tester,
    ) async {
      _useTallScreen(tester);
      await startTestApp(
        tester,
        auth: FakeAuthRepository(),
        accounts: FakeAccountRepository(),
        demoCatalog: true,
      );
      await openCategory(tester, en.categoryMachineryRental);
      expect(find.byType(DemoNotice), findsOneWidget);
      expect(find.text(en.demoNotice), findsOneWidget);
      expect(cardTitles(tester), [
        'Demo tractor rental 1',
        'Demo rotavator rental 2',
        'Demo harvester rental 3',
      ]);
      expect(
        find.descendant(
          of: find.byType(ListingCard),
          matching: find.byType(DemoBadge),
        ),
        findsNWidgets(3),
      );
      // Prices: Western digits, unit, sample label; "on request" not ₹0.
      expect(find.text(en.pricePerHour('₹800')), findsOneWidget);
      expect(find.text(en.pricePerAcre('₹1,500')), findsOneWidget);
      expect(find.text(en.priceOnRequest), findsOneWidget);
      expect(find.textContaining('₹0'), findsNothing);
      expect(find.text(en.priceIllustrative), findsNWidgets(3));
      // Areas and availability only where supplied.
      expect(find.text(en.listingServes('Sangli, Kolhapur')), findsOneWidget);
      expect(find.text('Sample text only: weekday mornings'), findsOneWidget);
      // No location chosen: all districts, with a prompt.
      expect(find.text(en.listAllDistricts), findsOneWidget);
      expect(find.text(en.browseChooseLocationPrompt), findsOneWidget);
    });

    testWidgets('limited to the chosen district', (tester) async {
      _useTallScreen(tester);
      await startTestApp(
        tester,
        auth: FakeAuthRepository(),
        accounts: FakeAccountRepository(),
        demoCatalog: true,
        savedSecure: {_key: '{"v":1,"district":"pune"}'},
      );
      await openCategory(tester, en.categoryMachineryRental);
      expect(find.text(en.listAreaLabel(en.districtPune)), findsOneWidget);
      expect(cardTitles(tester), ['Demo rotavator rental 2']);
      expect(find.text(en.browseChooseLocationPrompt), findsNothing);
    });

    testWidgets('search: English, Marathi, extra spaces, case', (tester) async {
      _useTallScreen(tester);
      await startTestApp(
        tester,
        auth: FakeAuthRepository(),
        accounts: FakeAccountRepository(),
        demoCatalog: true,
      );
      await openCategory(tester, en.categoryMachineryRental);

      await tester.enterText(searchBox(), '  TRACTOR  ');
      await tester.pumpAndSettle();
      expect(cardTitles(tester), ['Demo tractor rental 1']);

      await tester.enterText(searchBox(), 'हार्वेस्टर');
      await tester.pumpAndSettle();
      expect(cardTitles(tester), ['Demo harvester rental 3']);

      // Every word must match (title, description or provider name).
      await tester.enterText(searchBox(), 'ploughing driver');
      await tester.pumpAndSettle();
      expect(cardTitles(tester), ['Demo tractor rental 1']);

      await tester.enterText(searchBox(), 'no such service');
      await tester.pumpAndSettle();
      expect(find.text(en.listNoMatches), findsOneWidget);
      await tapVisible(tester, find.text(en.listSearchClear).last);
      expect(cardTitles(tester), hasLength(3));
    });

    testWidgets('Marathi list shows Marathi titles and labels', (tester) async {
      _useTallScreen(tester);
      await startTestApp(
        tester,
        auth: FakeAuthRepository(),
        accounts: FakeAccountRepository(),
        demoCatalog: true,
        phoneLocale: const Locale('mr', 'IN'),
      );
      await openCategory(tester, mr.categoryDroneSpraying);
      expect(find.text('डेमो ड्रोन फवारणी 1'), findsOneWidget);
      expect(find.text(mr.demoBadge), findsNWidgets(3));
      expect(find.text(mr.pricePerAcre('₹600')), findsOneWidget);
      expect(find.text(mr.pricePerDay('₹2,000')), findsOneWidget);
    });

    testWidgets('error state with Retry', (tester) async {
      _useTallScreen(tester);
      await startTestApp(
        tester,
        auth: FakeAuthRepository(),
        accounts: FakeAccountRepository(),
        overrides: [
          serviceCatalogRepositoryProvider.overrideWithValue(_FailingCatalog()),
        ],
      );
      await openCategory(tester, en.categoryConsultants);
      expect(find.text(en.errorNoConnection), findsOneWidget);
      expect(find.text(en.commonRetry), findsOneWidget);
    });
  });

  group('filters', () {
    Future<void> openFilters(WidgetTester tester) => tapVisible(
      tester,
      find.widgetWithIcon(OutlinedButton, Icons.tune_rounded),
    );

    Future<void> pickUnit(WidgetTester tester, String unit) async {
      await tapVisible(tester, find.text(en.unitAny).last);
      await tester.tap(find.text(unit).last);
      await tester.pumpAndSettle();
    }

    Finder priceField(String key) => find.descendant(
      of: find.byKey(ValueKey(key)),
      matching: find.byType(TextField),
    );

    testWidgets('price unit, range (inclusive), sort and clear', (
      tester,
    ) async {
      _useTallScreen(tester);
      await startTestApp(
        tester,
        auth: FakeAuthRepository(),
        accounts: FakeAccountRepository(),
        demoCatalog: true,
      );
      await openCategory(tester, en.categoryDroneSpraying);
      await tester.enterText(searchBox(), 'drone');
      await tester.pumpAndSettle();

      await openFilters(tester);
      // Without a unit, no price range or price order.
      expect(
        tester.widget<TextField>(priceField('min-price')).enabled,
        isFalse,
      );
      expect(
        tester
            .widget<ChoiceChip>(
              find.widgetWithText(ChoiceChip, en.filtersSortPriceLow),
            )
            .onSelected,
        isNull,
      );

      await pickUnit(tester, en.unitPerAcre);
      await tester.enterText(priceField('min-price'), '700');
      await tester.enterText(priceField('max-price'), '450');
      await tapVisible(tester, find.text(en.filtersApply));
      expect(find.text(en.filtersMinAboveMax), findsOneWidget);

      await tester.enterText(priceField('min-price'), '450');
      await tester.enterText(priceField('max-price'), '600');
      await tapVisible(
        tester,
        find.widgetWithText(ChoiceChip, en.filtersSortPriceLow),
      );
      await tapVisible(tester, find.text(en.filtersApply));
      // Per acre, ₹450–₹600 inclusive, cheapest first; per day excluded.
      expect(cardTitles(tester), [
        'Demo drone spraying 2',
        'Demo drone spraying 1',
      ]);
      expect(find.text(en.listFiltersButtonCount('3')), findsOneWidget);

      // Changing the unit clears the old range.
      await openFilters(tester);
      await tapVisible(tester, find.text(en.unitPerAcre).last);
      await tester.tap(find.text(en.unitPerDay).last);
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(priceField('min-price')).controller!.text,
        isEmpty,
      );
      await tapVisible(tester, find.text(en.filtersApply));
      expect(cardTitles(tester), ['Demo drone spraying 3']);

      // Clear filters: everything back, the search text stays.
      await openFilters(tester);
      await tapVisible(tester, find.text(en.filtersClear));
      expect(cardTitles(tester), hasLength(3));
      expect(find.text(en.listFiltersButton), findsOneWidget);
      expect(tester.widget<TextField>(searchBox()).controller!.text, 'drone');
    });

    testWidgets('a unit hides "on request" listings (never ₹0)', (
      tester,
    ) async {
      _useTallScreen(tester);
      await startTestApp(
        tester,
        auth: FakeAuthRepository(),
        accounts: FakeAccountRepository(),
        demoCatalog: true,
      );
      await openCategory(tester, en.categoryConsultants);
      expect(cardTitles(tester), hasLength(3));
      await openFilters(tester);
      await pickUnit(tester, en.unitPerVisit);
      await tester.enterText(priceField('min-price'), '0');
      await tapVisible(tester, find.text(en.filtersApply));
      expect(cardTitles(tester), [
        'Demo soil testing advice 1',
        'Demo crop advice 2',
      ]);
    });

    testWidgets('district filter, and "no matches" offers Clear filters', (
      tester,
    ) async {
      _useTallScreen(tester);
      await startTestApp(
        tester,
        auth: FakeAuthRepository(),
        accounts: FakeAccountRepository(),
        demoCatalog: true,
        savedSecure: {_key: '{"v":1,"district":"pune"}'},
      );
      await openCategory(tester, en.categoryConsultants);
      expect(cardTitles(tester), ['Demo crop advice 2']);

      await openFilters(tester);
      await tapVisible(tester, find.text(en.districtPune).last);
      await tester.tap(find.text(en.districtSolapur).last);
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text(en.filtersApply));
      expect(find.text(en.listNoMatches), findsOneWidget);
      expect(find.text(en.listAreaLabel(en.districtSolapur)), findsOneWidget);
      // The saved location is not changed by a filter.
      expect(await _savedLocation(), '{"v":1,"district":"pune"}');

      await tapVisible(tester, find.text(en.filtersClear).last);
      expect(cardTitles(tester), ['Demo crop advice 2']);
    });
  });

  group('details', () {
    testWidgets('read-only, honest, back keeps the search', (tester) async {
      _useTallScreen(tester);
      await startTestApp(
        tester,
        auth: FakeAuthRepository(),
        accounts: FakeAccountRepository(),
        demoCatalog: true,
      );
      await openCategory(tester, en.categoryMachineryRental);
      await tester.enterText(searchBox(), 'rotavator');
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('Demo rotavator rental 2'));

      expect(find.byType(ServiceDetailsScreen), findsOneWidget);
      expect(find.byType(DemoNotice), findsOneWidget);
      expect(find.byType(DemoBadge), findsOneWidget);
      for (final text in [
        en.detailsCategory,
        en.categoryMachineryRental,
        en.detailsAbout,
        en.detailsProvider,
        'Sample provider B',
        en.detailsAreas,
        en.districtPune,
        en.detailsPrice,
        en.pricePerAcre('₹1,500'),
        en.priceIllustrative,
        en.detailsAvailability,
        'Sample text only: weekday mornings',
        en.detailsVerification,
        en.detailsNotVerified,
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      // No booking, request, contact or "coming soon" action of any kind.
      final details = find.byType(ServiceDetailsScreen);
      for (final type in [
        FilledButton,
        ElevatedButton,
        OutlinedButton,
        FloatingActionButton,
      ]) {
        expect(
          find.descendant(of: details, matching: find.byType(type)),
          findsNothing,
          reason: '$type',
        );
      }
      final words = RegExp(
        r'book|request|call|contact|phone|coming soon|verified provider',
        caseSensitive: false,
      );
      for (final text in tester.widgetList<Text>(
        find.descendant(of: details, matching: find.byType(Text)),
      )) {
        final value = text.data ?? '';
        expect(words.hasMatch(value), isFalse, reason: value);
      }

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(ServiceListScreen), findsOneWidget);
      expect(
        tester.widget<TextField>(searchBox()).controller!.text,
        'rotavator',
      );
      expect(cardTitles(tester), ['Demo rotavator rental 2']);
    });

    testWidgets('missing availability has an honest fallback', (tester) async {
      _useTallScreen(tester);
      await startTestApp(
        tester,
        auth: FakeAuthRepository(),
        accounts: FakeAccountRepository(),
        demoCatalog: true,
      );
      await openCategory(tester, en.categoryConsultants);
      await tapVisible(tester, find.text('Demo irrigation advice 3'));
      expect(find.text(en.detailsAvailabilityMissing), findsOneWidget);
      expect(find.text(en.priceOnRequest), findsOneWidget);
    });

    testWidgets('an unknown listing shows "not available"', (tester) async {
      _useTallScreen(tester);
      await startTestApp(
        tester,
        auth: FakeAuthRepository(),
        accounts: FakeAccountRepository(),
        demoCatalog: true,
      );
      _router(tester)
          .go('/browse/category/consultants/service/demo-drone-spraying-1');
      await tester.pumpAndSettle();
      expect(find.text(en.detailsNotFound), findsOneWidget);
      await tapVisible(tester, find.text(en.detailsBackToList));
      expect(find.byType(ServiceListScreen), findsOneWidget);
    });

    testWidgets('an unknown category goes to the farmer home', (tester) async {
      _useTallScreen(tester);
      await startTestApp(
        tester,
        auth: FakeAuthRepository(),
        accounts: FakeAccountRepository(),
      );
      _router(tester).go('/browse/category/seeds');
      await tester.pumpAndSettle();
      expect(find.byType(FarmerHomeScreen), findsOneWidget);
    });
  });

  group('login from browsing returns there', () {
    Future<void> browseToDetails(WidgetTester tester) async {
      await chooseDistrict(tester, en.districtPune);
      await openCategory(tester, en.categoryDroneSpraying);
      await tester.enterText(searchBox(), 'soybean');
      await tester.pumpAndSettle();
      await tapVisible(
        tester,
        find.widgetWithIcon(OutlinedButton, Icons.tune_rounded),
      );
      await tapVisible(tester, find.text(en.unitAny).last);
      await tester.tap(find.text(en.unitPerDay).last);
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text(en.filtersApply));
      expect(cardTitles(tester), ['Demo drone spraying 3']);
      await tapVisible(tester, find.text('Demo drone spraying 3'));
      expect(find.byType(ServiceDetailsScreen), findsOneWidget);
    }

    Future<void> logIn(WidgetTester tester) async {
      await tapVisible(tester, find.byType(LoginAction));
      expect(find.byType(LoginScreen), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextFormField, en.authEmailLabel),
        'farmer@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, en.authPasswordLabel),
        'shetkari1',
      );
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, en.loginButton),
      );
    }

    Future<void> expectContextKept(WidgetTester tester) async {
      expect(find.byType(ServiceDetailsScreen), findsOneWidget);
      expect(find.text('Demo drone spraying 3'), findsOneWidget);
      // Signed in: no "Log in" button any more.
      expect(find.text(en.browseLogInButton), findsNothing);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(ServiceListScreen), findsOneWidget);
      expect(tester.widget<TextField>(searchBox()).controller!.text, 'soybean');
      expect(find.text(en.listFiltersButtonCount('1')), findsOneWidget);
      expect(find.text(en.listAreaLabel(en.districtPune)), findsOneWidget);
      expect(cardTitles(tester), ['Demo drone spraying 3']);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(FarmerHomeScreen), findsOneWidget);
      expect(find.text(en.districtPune), findsOneWidget);
      // Signed-in users can reach their home (with the mode switch).
      await tapVisible(tester, find.byTooltip(en.browseMyHome));
      expect(find.byType(HomeScreen), findsOneWidget);
    }

    testWidgets('existing account', (tester) async {
      _useTallScreen(tester);
      final auth = FakeAuthRepository();
      await startTestApp(
        tester,
        auth: auth,
        accounts: _ready(),
        demoCatalog: true,
      );
      await browseToDetails(tester);
      await logIn(tester);
      expect(auth.calls.last, 'signIn:farmer@example.com');
      await expectContextKept(tester);
    });

    testWidgets('new account: onboarding first, then back', (tester) async {
      _useTallScreen(tester);
      final accounts = FakeAccountRepository();
      await startTestApp(
        tester,
        auth: FakeAuthRepository(),
        accounts: accounts,
        demoCatalog: true,
      );
      await browseToDetails(tester);
      await logIn(tester);

      // Onboarding is still enforced before returning.
      await tester.enterText(
        find.widgetWithText(TextFormField, en.profileNameLabel),
        'Ramesh',
      );
      await tapVisible(tester, find.byType(DropdownButtonFormField<District>));
      await tester.tap(find.text(en.districtSatara).last);
      await tester.pumpAndSettle();
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, en.profileSaveButton),
      );
      await tapVisible(tester, find.text(en.roleFarmer));
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, en.chooseRoleButton),
      );
      expect(accounts.roles, {AppRole.farmer});
      await expectContextKept(tester);
    });

    testWidgets('login from the farmer home itself goes to the home screen', (
      tester,
    ) async {
      _useTallScreen(tester);
      await startTestApp(
        tester,
        auth: FakeAuthRepository(),
        accounts: _ready(),
        demoCatalog: true,
      );
      await logIn(tester);
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('backing out of login, then logging in later from the '
        'home, does not jump to the old screen', (tester) async {
      _useTallScreen(tester);
      await startTestApp(
        tester,
        auth: FakeAuthRepository(),
        accounts: _ready(),
        demoCatalog: true,
      );
      await openCategory(tester, en.categoryConsultants);
      await tapVisible(tester, find.byType(LoginAction));
      await tapVisible(tester, find.text(en.loginContinueBrowsing));
      expect(find.byType(ServiceListScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(FarmerHomeScreen), findsOneWidget);
      await logIn(tester);
      expect(find.byType(HomeScreen), findsOneWidget);
    });
  });

  group('signed-in home', () {
    testWidgets('farmer mode shows the farmer home and the mode switch', (
      tester,
    ) async {
      _useTallScreen(tester);
      await startTestApp(
        tester,
        auth: FakeAuthRepository(initial: _signedIn),
        accounts: _ready(roles: {AppRole.farmer, AppRole.serviceProvider}),
        demoCatalog: true,
      );
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text(en.homeFarmerMode), findsOneWidget);
      expect(find.byType(CategoryCard), findsNWidgets(3));
      expect(
        find.text(en.switchModeButton(en.homeProviderMode)),
        findsOneWidget,
      );
      await openCategory(tester, en.categoryConsultants);
      expect(find.byType(ServiceListScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('provider mode is unchanged: no farmer home', (tester) async {
      _useTallScreen(tester);
      await startTestApp(
        tester,
        auth: FakeAuthRepository(initial: _signedIn),
        accounts: _ready(roles: {AppRole.serviceProvider}),
      );
      expect(find.text(en.homeProviderMode), findsOneWidget);
      expect(find.text(en.homeProviderComingSoon), findsOneWidget);
      expect(find.byType(CategoryCard), findsNothing);
      expect(find.text(en.locationSuggestionTitle), findsNothing);
    });
  });
}
