// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'WageProof';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get changeLanguage => 'Change language';

  @override
  String get noWorkYet => 'No work added yet';

  @override
  String get addWork => 'Add work';

  @override
  String get comingSoon => 'Coming soon';
}
