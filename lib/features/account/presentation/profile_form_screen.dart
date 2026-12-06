import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/locale_controller.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/widgets/busy_button.dart';
import '../../../core/widgets/form_message.dart';
import '../../../core/widgets/language_button.dart';
import '../../../l10n/app_localizations.dart';
import '../application/account_providers.dart';
import '../domain/account.dart';
import 'account_labels.dart';
import '../../../core/widgets/revalidate_on_locale_change.dart';

/// Profile details form, used both right after registration
/// ([editing] false) and from the account screen ([editing] true).
class ProfileFormScreen extends ConsumerStatefulWidget {
  const ProfileFormScreen({super.key, this.editing = false});

  final bool editing;

  @override
  ConsumerState<ProfileFormScreen> createState() => _ProfileFormScreenState();
}

class _ProfileFormScreenState extends ConsumerState<ProfileFormScreen>
    with RevalidateOnLocaleChange<ProfileFormScreen> {
  final _formKey = GlobalKey<FormState>();

  @override
  GlobalKey<FormState> get formKey => _formKey;
  late final TextEditingController _name;
  District? _district;
  AppLanguage? _language;
  bool _busy = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(currentAccountProvider)?.profile;
    _name = TextEditingController(text: profile?.displayName);
    _district = profile?.district;
    _language = profile?.preferredLanguage;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    markSubmitted();
    if (!_formKey.currentState!.validate()) return;
    final language =
        _language ??
        AppLanguage.fromCode(Localizations.localeOf(context).languageCode) ??
        AppLanguage.mr;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(accountProvider.notifier)
          .saveProfile(
            ProfileDraft(
              displayName: _name.text,
              district: _district!,
              preferredLanguage: language,
            ),
          );
      await ref
          .read(localeControllerProvider.notifier)
          .setLanguage(language.code);
      if (widget.editing) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.profileSaved)));
        if (mounted && context.canPop()) context.pop();
      }
      // When not editing, the router moves on to role selection.
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final error = _error;
    final selectedLanguage =
        _language ??
        AppLanguage.fromCode(Localizations.localeOf(context).languageCode);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profileTitle),
        automaticallyImplyLeading: widget.editing,
        actions: const [LanguageButton()],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!widget.editing) ...[
                  Text(l10n.profileIntro, style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 16),
                ],
                TextFormField(
                  controller: _name,
                  enabled: !_busy,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.name],
                  decoration: InputDecoration(
                    labelText: l10n.profileNameLabel,
                    prefixIcon: const Icon(Icons.person_outline_rounded),
                    border: const OutlineInputBorder(),
                    errorMaxLines: 3,
                  ),
                  validator: (value) =>
                      profileIssueMessage(l10n, validateDisplayName(value)),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<District>(
                  initialValue: _district,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.profileDistrictLabel,
                    prefixIcon: const Icon(Icons.location_on_outlined),
                    border: const OutlineInputBorder(),
                    errorMaxLines: 3,
                  ),
                  items: [
                    for (final district in District.values)
                      DropdownMenuItem(
                        value: district,
                        child: Text(districtName(l10n, district)),
                      ),
                  ],
                  onChanged: _busy
                      ? null
                      : (value) => setState(() => _district = value),
                  validator: (value) =>
                      value == null ? l10n.validationDistrictRequired : null,
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.profileLanguageLabel,
                  style: theme.textTheme.titleMedium,
                ),
                RadioGroup<AppLanguage>(
                  groupValue: selectedLanguage,
                  onChanged: (value) {
                    if (!_busy) setState(() => _language = value);
                  },
                  child: Column(
                    children: [
                      for (final language in AppLanguage.values)
                        RadioListTile<AppLanguage>(
                          value: language,
                          contentPadding: EdgeInsets.zero,
                          title: Text(languageName(l10n, language)),
                        ),
                    ],
                  ),
                ),
                if (error != null) FormMessage.error(errorMessage(l10n, error)),
                const SizedBox(height: 16),
                BusyButton(
                  label: widget.editing
                      ? l10n.commonSave
                      : l10n.profileSaveButton,
                  icon: Icons.check_rounded,
                  busy: _busy,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
