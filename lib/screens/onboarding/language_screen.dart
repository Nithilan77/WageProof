import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../widgets/big_button.dart';

// Each language is shown in its own script, so these are never translated.
const _languages = {'en': 'English', 'ta': 'தமிழ்', 'hi': 'हिन्दी'};

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key, required this.onSelected});

  final Future<void> Function(String code) onSelected;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        // ListView scrolls when large text does not fit.
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Icon(Icons.language, size: 64),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)!.chooseLanguage,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            for (final MapEntry(key: code, value: name) in _languages.entries)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: BigButton(
                  icon: Icons.translate,
                  label: name,
                  onPressed: () async {
                    await onSelected(code);
                    // On first launch this screen is already replaced by Home.
                    if (context.mounted && Navigator.canPop(context)) {
                      Navigator.pop(context);
                    }
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}