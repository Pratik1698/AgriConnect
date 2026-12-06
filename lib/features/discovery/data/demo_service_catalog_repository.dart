import 'package:flutter/foundation.dart';

import '../../../core/text/localized_text.dart';
import '../domain/pricing.dart';
import '../domain/service_catalog_repository.dart';
import '../domain/service_category.dart';
import '../domain/service_listing.dart';

/// Made-up listings that show how the app works. NOT real services.
///
/// Rules for this data (checked by tests):
/// - every listing is marked [ServiceListing.isDemo], not verified, and has
///   an illustrative price;
/// - titles say "Demo", provider names say "Sample provider";
/// - no real business, person, phone number, address, rating or review;
/// - every listing serves whole pilot districts (no invented villages).
///
/// Shown only in debug builds that explicitly ask for it (see
/// `demoCatalogAllowed`). Creating it in a release build fails.
class DemoServiceCatalogRepository implements ServiceCatalogRepository {
  DemoServiceCatalogRepository() {
    if (kReleaseMode) {
      throw StateError('The demo catalogue is not allowed in release builds');
    }
  }

  late final List<ServiceListing> _listings = _buildDemoListings();

  /// Every demo listing, in catalogue order. For tests.
  @visibleForTesting
  List<ServiceListing> get allListings => _listings;

  @override
  bool get isDemo => true;

  @override
  Future<List<ServiceListing>> listings(ServiceCategory category) async =>
      List.unmodifiable(_listings.where((l) => l.category == category));

  @override
  Future<ServiceListing?> listing(String id) async =>
      _listings.where((l) => l.id == id).firstOrNull;
}

final LocalizedText _sampleNotice = LocalizedText(
  en:
      'Sample listing to show how AgriConnect works. '
      'This is not a real service, provider or price.',
  mr:
      'कृषीकनेक्ट कसे काम करते हे दाखवण्यासाठी नमुना माहिती. '
      'ही खरी सेवा, पुरवठादार किंवा किंमत नाही.',
);

ProviderSummary _provider(String letter) => ProviderSummary(
  id: 'sample-provider-${letter.toLowerCase()}',
  displayName: LocalizedText(
    en: 'Sample provider $letter',
    mr: 'नमुना सेवा पुरवठादार $letter',
  ),
);

Pricing _price(int rupees, PriceUnit unit) =>
    Pricing.fixed(rupees: rupees, unit: unit, isIllustrative: true);

const Pricing _onRequest = Pricing.onRequest(isIllustrative: true);

ServiceListing _demo({
  required String id,
  required ServiceCategory category,
  required String titleEn,
  required String titleMr,
  required String exampleEn,
  required String exampleMr,
  required String providerLetter,
  required List<String> districts,
  required Pricing pricing,
  LocalizedText? availability,
}) => ServiceListing(
  id: id,
  category: category,
  title: LocalizedText(en: titleEn, mr: titleMr),
  description: LocalizedText(
    en: '$exampleEn ${_sampleNotice.en}',
    mr: '$exampleMr ${_sampleNotice.mr}',
  ),
  provider: _provider(providerLetter),
  areasServed: districts,
  pricing: pricing,
  availability: availability,
  isDemo: true,
);

List<ServiceListing> _buildDemoListings() => [
  _demo(
    id: 'demo-tractor-rental-1',
    category: ServiceCategory.machineryRental,
    titleEn: 'Demo tractor rental 1',
    titleMr: 'डेमो ट्रॅक्टर भाडे 1',
    exampleEn: 'Example: tractor with driver for ploughing.',
    exampleMr: 'उदाहरण: नांगरणीसाठी चालकासह ट्रॅक्टर.',
    providerLetter: 'A',
    districts: ['sangli', 'kolhapur'],
    pricing: _price(800, PriceUnit.perHour),
  ),
  _demo(
    id: 'demo-rotavator-rental-2',
    category: ServiceCategory.machineryRental,
    titleEn: 'Demo rotavator rental 2',
    titleMr: 'डेमो रोटाव्हेटर भाडे 2',
    exampleEn: 'Example: rotavator for preparing the soil.',
    exampleMr: 'उदाहरण: जमीन तयार करण्यासाठी रोटाव्हेटर.',
    providerLetter: 'B',
    districts: ['pune'],
    pricing: _price(1500, PriceUnit.perAcre),
    availability: LocalizedText(
      en: 'Sample text only: weekday mornings',
      mr: 'फक्त नमुना मजकूर: आठवड्याच्या दिवशी सकाळी',
    ),
  ),
  _demo(
    id: 'demo-harvester-rental-3',
    category: ServiceCategory.machineryRental,
    titleEn: 'Demo harvester rental 3',
    titleMr: 'डेमो हार्वेस्टर भाडे 3',
    exampleEn: 'Example: combine harvester for wheat and soybean.',
    exampleMr: 'उदाहरण: गहू आणि सोयाबीनसाठी कंबाइन हार्वेस्टर.',
    providerLetter: 'C',
    districts: ['satara', 'solapur'],
    pricing: _onRequest,
  ),
  _demo(
    id: 'demo-soil-advice-1',
    category: ServiceCategory.consultants,
    titleEn: 'Demo soil testing advice 1',
    titleMr: 'डेमो माती परीक्षण सल्ला 1',
    exampleEn: 'Example: advice on a soil test report.',
    exampleMr: 'उदाहरण: माती परीक्षण अहवालावर सल्ला.',
    providerLetter: 'D',
    districts: ['sangli'],
    pricing: _price(500, PriceUnit.perVisit),
  ),
  _demo(
    id: 'demo-crop-advice-2',
    category: ServiceCategory.consultants,
    titleEn: 'Demo crop advice 2',
    titleMr: 'डेमो पीक सल्ला 2',
    exampleEn: 'Example: advice on crop planning and pests.',
    exampleMr: 'उदाहरण: पीक नियोजन आणि कीड यांवर सल्ला.',
    providerLetter: 'E',
    districts: ['pune', 'satara'],
    pricing: _price(300, PriceUnit.perVisit),
  ),
  _demo(
    id: 'demo-irrigation-advice-3',
    category: ServiceCategory.consultants,
    titleEn: 'Demo irrigation advice 3',
    titleMr: 'डेमो सिंचन सल्ला 3',
    exampleEn: 'Example: advice on drip irrigation.',
    exampleMr: 'उदाहरण: ठिबक सिंचनावर सल्ला.',
    providerLetter: 'F',
    districts: ['kolhapur'],
    pricing: _onRequest,
  ),
  _demo(
    id: 'demo-drone-spraying-1',
    category: ServiceCategory.droneSpraying,
    titleEn: 'Demo drone spraying 1',
    titleMr: 'डेमो ड्रोन फवारणी 1',
    exampleEn: 'Example: drone spraying for sugarcane.',
    exampleMr: 'उदाहरण: उसासाठी ड्रोन फवारणी.',
    providerLetter: 'G',
    districts: ['kolhapur', 'sangli'],
    pricing: _price(600, PriceUnit.perAcre),
  ),
  _demo(
    id: 'demo-drone-spraying-2',
    category: ServiceCategory.droneSpraying,
    titleEn: 'Demo drone spraying 2',
    titleMr: 'डेमो ड्रोन फवारणी 2',
    exampleEn: 'Example: drone spraying for grapes.',
    exampleMr: 'उदाहरण: द्राक्षांसाठी ड्रोन फवारणी.',
    providerLetter: 'H',
    districts: ['solapur'],
    pricing: _price(450, PriceUnit.perAcre),
  ),
  _demo(
    id: 'demo-drone-spraying-3',
    category: ServiceCategory.droneSpraying,
    titleEn: 'Demo drone spraying 3',
    titleMr: 'डेमो ड्रोन फवारणी 3',
    exampleEn: 'Example: drone spraying for soybean.',
    exampleMr: 'उदाहरण: सोयाबीनसाठी ड्रोन फवारणी.',
    providerLetter: 'I',
    districts: ['pune', 'satara'],
    pricing: _price(2000, PriceUnit.perDay),
  ),
];
