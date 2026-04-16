import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';

class HouseholdScreen extends StatelessWidget {
  const HouseholdScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.household)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          ListTile(
            title: Text(l10n.demoHousehold),
            subtitle: Text('${l10n.village}: Panchtatva'),
          ),
        ],
      ),
    );
  }
}
