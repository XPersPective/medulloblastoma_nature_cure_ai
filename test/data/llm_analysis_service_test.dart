import 'package:flutter_test/flutter_test.dart';
import 'package:medulloblastoma_nature_cure_ai/data/services/llm_analysis_service.dart';
import 'package:medulloblastoma_nature_cure_ai/domain/models/medulloblastoma_subtype.dart';
import 'package:medulloblastoma_nature_cure_ai/domain/models/natural_compound.dart';
import 'package:uuid/uuid.dart';

import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  late LlmAnalysisService service;

  setUp(() {
    service = LlmAnalysisService();
  });

  test('Simulation parses basic inputs correctly', () async {
    final subtype = MedulloblastomaSubtype(
      id: const Uuid().v4(),
      name: 'WNT',
      category: SubtypeCategory.wnt,
      description: 'Test',
      cellularMechanisms: ['CTNNB1']
    );

    final compound = NaturalCompound(
      id: const Uuid().v4(),
      name: 'Test Compound',
      pubChemCid: '1234',
      source: 'Test Source',
      description: 'Test Desc',
      knownTargets: ['CTNNB1'],
      molecularFormula: 'H2O'
    );

    // If apiKey is empty, it returns a mock result.
    final result = await service.runSimulationAnalysis(subtype: subtype, compounds: [compound]);

    expect(result.efficacyScore, greaterThan(0));
    expect(result.toxicityScore, greaterThan(0));
    expect(result.aiInterpretation, isNotEmpty);
  });
}
