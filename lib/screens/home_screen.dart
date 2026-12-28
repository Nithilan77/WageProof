import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../widgets/big_button.dart';

// Placeholder. The engagement list comes in Week 2.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(text.appTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.language),
            tooltip: text.changeLanguage,
            onPressed: () => Navigator.pushNamed(context, '/language'),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Icon(Icons.work_outline, size: 64),
            const SizedBox(height: 16),
            Text(text.noWorkYet, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            BigButton(
              icon: Icons.add,
              label: text.addWork,
              onPressed: () => ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(text.comingSoon))),
            ),
          ],
        ),
      ),
    );
  }
}