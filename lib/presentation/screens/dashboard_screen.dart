import 'package:flutter/material.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Active Autonomous Simulations',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const CircularProgressIndicator(),
              title: const Text('Testing Curcumin vs SHH Subtype'),
              subtitle: const Text('Running AI bindings prediction...'),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            'Recent Literature Discoveries',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.article),
              title: const Text('New WNT Pathway Inhibitor Identified in Ayurveda'),
              subtitle: const Text('Source: EuropePMC (2024)'),
            ),
          ),
        ],
      ),
    );
  }
}
