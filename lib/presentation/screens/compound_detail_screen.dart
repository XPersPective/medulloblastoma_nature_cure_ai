import 'package:flutter/material.dart';
import '../../domain/models/natural_compound.dart';
import '../../l10n/app_localizations.dart';

class CompoundDetailScreen extends StatelessWidget {
  final NaturalCompound compound;

  const CompoundDetailScreen({Key? key, required this.compound}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(compound.name),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Molecular Formula', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    Text(compound.molecularFormula, style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.teal)),
                    const SizedBox(height: 16),
                    Text('PubChem CID', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    Text(compound.pubChemCid, style: const TextStyle(fontSize: 16)),
                    const SizedBox(height: 16),
                    Text('Source', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    Text(compound.source, style: const TextStyle(fontSize: 16)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text('Description', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(compound.description, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 24),
            Text('Known Targets', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8.0,
              children: compound.knownTargets.map((target) => Chip(
                label: Text(target),
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              )).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
