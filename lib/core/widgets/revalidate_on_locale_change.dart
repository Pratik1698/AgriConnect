import 'package:flutter/widgets.dart';

/// Checks a submitted form again after the app language changes, so the
/// messages it shows switch to the new language.
///
/// Call [markSubmitted] when the user submits the form. Forms that were
/// never submitted show no messages and are left alone.
mixin RevalidateOnLocaleChange<T extends StatefulWidget> on State<T> {
  /// The key of the form to check again.
  GlobalKey<FormState> get formKey;

  bool _submitted = false;
  Locale? _locale;

  void markSubmitted() => _submitted = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context);
    final previous = _locale;
    _locale = locale;
    if (!_submitted || previous == null || previous == locale) return;
    // After this frame the fields have been rebuilt with validators in the
    // new language.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) formKey.currentState?.validate();
    });
  }
}
