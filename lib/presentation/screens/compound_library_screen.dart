import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:medulloblastoma_nature_cure_ai/domain/models/natural_compound.dart';
import 'package:medulloblastoma_nature_cure_ai/domain/repositories/data_repository.dart';
import 'package:medulloblastoma_nature_cure_ai/presentation/screens/compound_detail_screen.dart';
import 'package:medulloblastoma_nature_cure_ai/l10n/app_localizations.dart';
import 'package:medulloblastoma_nature_cure_ai/core/widgets/glass_card.dart';
import 'package:flutter_animate/flutter_animate.dart';

class CompoundLibraryScreen extends StatelessWidget {
  const CompoundLibraryScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final repo = Provider.of<DataRepository>(context, listen: false);

    return FutureBuilder<List<NaturalCompound>>(
      future: repo.getCompounds(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final compounds = snapshot.data ?? [];
        return ListView.builder(
          padding: const EdgeInsets.all(16.0),
          itemCount: compounds.length,
          itemBuilder: (context, index) {
            final compound = compounds[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: InkWell(
                onTap: () {
                  // This is fine to push, it acts as a detail screen so it will have its own AppBar and Back Button
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CompoundDetailScreen(compound: compound),
                    ),
                  );
                },
                child: GlassCard(
                  height: 100, // Fixed height for GlassmorphicContainer
                  child: Row(
                    children: [
                      const Icon(Icons.science, color: Colors.cyanAccent, size: 40),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              compound.name,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              compound.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios, color: Colors.white54),
                    ],
                  ),
                ),
              ).animate().fadeIn(delay: Duration(milliseconds: 100 * index)).slideX(),
            );
          },
        );
      },
    );
  }
}
