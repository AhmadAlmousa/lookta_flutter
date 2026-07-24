import 'package:flutter/widgets.dart';

import 'generated/app_localizations.dart';

/// Convenient access to generated localized strings.
extension LooktaLocalizationsContext on BuildContext {
  /// Returns the active generated localization bundle.
  AppLocalizations get l10n => AppLocalizations.of(this);
}
