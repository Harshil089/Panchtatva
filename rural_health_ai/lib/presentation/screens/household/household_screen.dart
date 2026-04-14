import 'package:flutter/material.dart';

class HouseholdScreen extends StatelessWidget {
  const HouseholdScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Household')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: const [
          ListTile(
            title: Text('Demo household'),
            subtitle: Text('Village: Panchtatva'),
          ),
        ],
      ),
    );
  }
}
