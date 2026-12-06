import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/service_category.dart';

String categoryName(AppLocalizations l10n, ServiceCategory category) =>
    switch (category) {
      ServiceCategory.machineryRental => l10n.categoryMachineryRental,
      ServiceCategory.consultants => l10n.categoryConsultants,
      ServiceCategory.droneSpraying => l10n.categoryDroneSpraying,
    };

String categoryDescription(AppLocalizations l10n, ServiceCategory category) =>
    switch (category) {
      ServiceCategory.machineryRental =>
        l10n.categoryMachineryRentalDescription,
      ServiceCategory.consultants => l10n.categoryConsultantsDescription,
      ServiceCategory.droneSpraying => l10n.categoryDroneSprayingDescription,
    };

/// Icon shown next to the category name (for users who read less easily).
IconData categoryIcon(ServiceCategory category) => switch (category) {
  ServiceCategory.machineryRental => Icons.agriculture_rounded,
  ServiceCategory.consultants => Icons.support_agent_rounded,
  ServiceCategory.droneSpraying => Icons.flight_takeoff_rounded,
};
