/// The service categories of the MVP. Exactly these three; adding one needs
/// an approved decision.
enum ServiceCategory {
  machineryRental('machinery-rental'),
  consultants('consultants'),
  droneSpraying('drone-spraying');

  const ServiceCategory(this.slug);

  /// Stable identifier used in routes.
  final String slug;

  /// The category with [slug], or null if it is unknown.
  static ServiceCategory? fromSlug(String? slug) {
    for (final category in values) {
      if (category.slug == slug) return category;
    }
    return null;
  }
}
