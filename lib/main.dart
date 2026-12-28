import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';
import 'l10n/app_localizations.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding/language_screen.dart';
import 'theme.dart';

Future<void> main() async {
  // Needed before using a plugin ahead of runApp.
  WidgetsFlutterBinding.ensureInitialized();
  // Only reads the local config, no network call, so offline launch still works.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final prefs = await SharedPreferences.getInstance();
  runApp(WageProofApp(prefs: prefs));
}

class WageProofApp extends StatefulWidget {
  const WageProofApp({super.key, required this.prefs});

  final SharedPreferences prefs;

  @override
  State<WageProofApp> createState() => _WageProofAppState();
}

class _WageProofAppState extends State<WageProofApp> {
  late String? _code = widget.prefs.getString('language');

  Future<void> _setLanguage(String code) async {
    await widget.prefs.setString('language', code);
    setState(() => _code = code);
  }

  @override
  Widget build(BuildContext context) {
    final code = _code;
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      theme: appTheme,
      locale: code == null ? null : Locale(code),
      supportedLocales: AppLocalizations.supportedLocales,
      // Material translations must come from material_ui.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      routes: {
        '/language': (_) => LanguageScreen(onSelected: _setLanguage),
      },
      home: code == null
          ? LanguageScreen(onSelected: _setLanguage)
          : const HomeScreen(),
    );
  }
}