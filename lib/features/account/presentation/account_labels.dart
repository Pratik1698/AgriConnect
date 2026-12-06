import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/account.dart';

String roleName(AppLocalizations l10n, AppRole role) => switch (role) {
  AppRole.farmer => l10n.roleFarmer,
  AppRole.serviceProvider => l10n.roleServiceProvider,
};

String roleDescription(AppLocalizations l10n, AppRole role) => switch (role) {
  AppRole.farmer => l10n.roleFarmerDescription,
  AppRole.serviceProvider => l10n.roleServiceProviderDescription,
};

String modeName(AppLocalizations l10n, AppRole role) => switch (role) {
  AppRole.farmer => l10n.homeFarmerMode,
  AppRole.serviceProvider => l10n.homeProviderMode,
};

IconData roleIcon(AppRole role) => switch (role) {
  AppRole.farmer => Icons.agriculture_rounded,
  AppRole.serviceProvider => Icons.handyman_rounded,
};

String districtName(AppLocalizations l10n, District district) =>
    switch (district) {
      District.sangli => l10n.districtSangli,
      District.kolhapur => l10n.districtKolhapur,
      District.satara => l10n.districtSatara,
      District.pune => l10n.districtPune,
      District.solapur => l10n.districtSolapur,
    };

String languageName(AppLocalizations l10n, AppLanguage language) =>
    switch (language) {
      AppLanguage.en => l10n.languageEnglish,
      AppLanguage.mr => l10n.languageMarathi,
    };

String? profileIssueMessage(AppLocalizations l10n, ProfileInputIssue? issue) {
  return switch (issue) {
    null => null,
    ProfileInputIssue.nameRequired => l10n.validationNameRequired,
    ProfileInputIssue.nameTooLong => l10n.validationNameTooLong,
  };
}
