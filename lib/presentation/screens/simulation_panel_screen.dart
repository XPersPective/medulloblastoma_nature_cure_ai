import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:medulloblastoma_nature_cure_ai/domain/models/medulloblastoma_subtype.dart';
import 'package:medulloblastoma_nature_cure_ai/domain/models/natural_compound.dart';
import 'package:medulloblastoma_nature_cure_ai/domain/models/in_silico_simulation_result.dart';
import 'package:medulloblastoma_nature_cure_ai/domain/repositories/data_repository.dart';
import 'package:medulloblastoma_nature_cure_ai/data/services/llm_analysis_service.dart';
import 'package:medulloblastoma_nature_cure_ai/data/services/live_research_service.dart';
import 'package:medulloblastoma_nature_cure_ai/l10n/app_localizations.dart';
import 'package:medulloblastoma_nature_cure_ai/core/widgets/glass_card.dart';
import 'package:flutter_animate/flutter_animate.dart';

class SimulationPanelScreen extends StatefulWidget {
  const SimulationPanelScreen({super.key});

  @override
  _SimulationPanelScreenState createState() => _SimulationPanelScreenState();
}

class _SimulationPanelScreenState extends State<SimulationPanelScreen> {
  final LlmAnalysisService _llmService = LlmAnalysisService();
  final LiveResearchService _liveResearchService = LiveResearchService();

  MedulloblastomaSubtype? _selectedSubtype;
  NaturalCompound? _selectedCompound;
  
  bool _isResearching = false;
  List<NaturalCompound> _discoveredCompounds = [];

  bool _isSimulating = false;
  InSilicoSimulationResult? _result;

  Future<void> _runLiveResearch() async {
    if (_selectedSubtype == null) return;
    setState(() {
      _isResearching = true;
      _discoveredCompounds = [];
      _selectedCompound = null;
      _result = null;
    });

    final results = await _liveResearchService.runLiveDiscovery(_selectedSubtype!);

    setState(() {
      _discoveredCompounds = results;
      _isResearching = false;
    });
  }

  Future<void> _runSimulation() async {
    if (_selectedSubtype == null || _selectedCompound == null) return;
    
    final repo = Provider.of<DataRepository>(context, listen: false);
    
    setState(() {
      _isSimulating = true;
      _result = null;
    });

    try {
      final res = await _llmService.runSimulationAnalysis(
        subtype: _selectedSubtype!,
        compounds: [_selectedCompound!],
      );
      
      await repo.saveSimulationResult(res);

      setState(() {
        _result = res;
        _isSimulating = false;
      });
    } catch (e) {
      setState(() {
        _isSimulating = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = Provider.of<DataRepository>(context, listen: false);

    return FutureBuilder<List<MedulloblastomaSubtype>>(
      future: repo.getSubtypes(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        
        final subtypes = snapshot.data ?? [];

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // STEP 1: SELECT SUBTYPE
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.selectSubtype,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.cyanAccent),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(border: OutlineInputBorder()),
                        value: _selectedSubtype?.id,
                        items: subtypes.map((s) {
                          return DropdownMenuItem(value: s.id, child: Text(s.name));
                        }).toList(),
                        onChanged: (val) {
                          setState(() {
                            _selectedSubtype = subtypes.firstWhere((s) => s.id == val);
                            _discoveredCompounds = [];
                            _selectedCompound = null;
                            _result = null;
                          });
                        },
                      ),
                      if (_selectedSubtype != null) ...[
                        const SizedBox(height: 16),
                        Text('Mechanism: ${_selectedSubtype!.cellularMechanisms.join(", ")}', style: const TextStyle(color: Colors.orangeAccent)),
                        Text('Profile: ${_selectedSubtype!.description}'),
                      ]
                    ],
                  ),
                ).animate().fadeIn(),

                const SizedBox(height: 16),

                // STEP 2: LIVE RESEARCH
                if (_selectedSubtype != null)
                  ElevatedButton.icon(
                    onPressed: _isResearching ? null : _runLiveResearch,
                    icon: _isResearching ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.travel_explore),
                    label: Text(AppLocalizations.of(context)!.runResearch),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white, padding: const EdgeInsets.all(16)),
                  ).animate().scale(),

                const SizedBox(height: 16),

                // STEP 3: SELECT COMPOUND
                if (_discoveredCompounds.isNotEmpty)
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.selectCompound,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.greenAccent),
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          decoration: const InputDecoration(border: OutlineInputBorder()),
                          value: _selectedCompound?.id,
                          items: _discoveredCompounds.map((c) {
                            return DropdownMenuItem(value: c.id, child: Text(c.name));
                          }).toList(),
                          onChanged: (val) {
                            setState(() {
                              _selectedCompound = _discoveredCompounds.firstWhere((c) => c.id == val);
                            });
                          },
                        ),
                        if (_selectedCompound != null) ...[
                          const SizedBox(height: 16),
                          Text('Target Mechanism: ${_selectedCompound!.knownTargets.join(", ")}', style: const TextStyle(color: Colors.orangeAccent)),
                          Text('Source: ${_selectedCompound!.source}'),
                        ]
                      ],
                    ),
                  ).animate().slideY(),

                const SizedBox(height: 16),

                // STEP 4: RUN SIMULATION
                if (_selectedCompound != null)
                  ElevatedButton.icon(
                    onPressed: _isSimulating ? null : _runSimulation,
                    icon: _isSimulating ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.biotech),
                    label: Text(AppLocalizations.of(context)!.runSimulation),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade800, foregroundColor: Colors.white, padding: const EdgeInsets.all(16)),
                  ).animate().scale(),

                const SizedBox(height: 24),

                // STEP 5: PROTOCOL & RISK ASSESSMENT (RESULTS)
                if (_result != null)
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(AppLocalizations.of(context)!.prescription, style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.purpleAccent, fontWeight: FontWeight.bold)),
                        const Divider(color: Colors.white24),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildScoreIndicator(AppLocalizations.of(context)!.efficacyScore, _result!.efficacyScore, Colors.greenAccent),
                            _buildScoreIndicator(AppLocalizations.of(context)!.toxicityScore, _result!.toxicityScore, Colors.redAccent),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Text('AI Risk Assessment & Protocol', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.cyanAccent)),
                        const SizedBox(height: 8),
                        Text(_result!.aiInterpretation, style: const TextStyle(height: 1.5, fontSize: 16)),
                      ],
                    ),
                  ).animate().fadeIn(duration: const Duration(milliseconds: 600)).slideY(begin: 0.2),
              ],
            ),
          );
      },
    );
  }

  Widget _buildScoreIndicator(String label, double score, Color color) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 80,
              height: 80,
              child: CircularProgressIndicator(
                value: score / 100,
                color: color,
                backgroundColor: Colors.white10,
                strokeWidth: 8,
              ),
            ),
            Text('${score.toStringAsFixed(1)}%', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}
