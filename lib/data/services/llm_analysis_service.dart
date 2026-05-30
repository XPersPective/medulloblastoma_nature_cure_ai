import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/models/in_silico_simulation_result.dart';
import '../../domain/models/medulloblastoma_subtype.dart';
import '../../domain/models/natural_compound.dart';
import 'package:uuid/uuid.dart';

class LlmAnalysisService {
  Future<Map<String, String>> _getApiCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final baseUrl = prefs.getString('llm_base_url') ?? 'https://openrouter.ai/api/v1/chat/completions';
    // Fallback is empty. Users must set the key via AiSettingsScreen.
    final apiKey = prefs.getString('llm_api_key') ?? '';
    final modelName = prefs.getString('llm_model_name') ?? 'google/gemini-pro';
    return {'baseUrl': baseUrl, 'apiKey': apiKey, 'modelName': modelName};
  }

  Future<InSilicoSimulationResult> runSimulationAnalysis({
    required MedulloblastomaSubtype subtype,
    required List<NaturalCompound> compounds,
  }) async {
    final creds = await _getApiCredentials();
    
    // Fallback Mock mode if no API key is provided
    if (creds['apiKey']!.isEmpty) {
      await Future.delayed(const Duration(seconds: 2));
      return InSilicoSimulationResult(
        id: const Uuid().v4(),
        timestamp: DateTime.now(),
        targetSubtype: subtype,
        testedCompounds: compounds,
        efficacyScore: 0.75,
        toxicityScore: 0.20,
        synergyScore: compounds.length > 1 ? 0.85 : 0.0,
        aiInterpretation: "Mock Interpretation: The provided compound(s) show promising binding affinity to ${subtype.name} mechanisms.",
        suggestedMechanismOfAction: "Competitive inhibition at the primary receptor site.",
      );
    }

    // Prepare Prompt
    final compoundNames = compounds.map((c) => c.name).join(', ');
    final prompt = '''
      Act as an advanced in-silico oncology simulator.
      Analyze the interaction between the following Medulloblastoma subtype and natural compounds.
      
      Target Subtype: ${subtype.name} (${subtype.category.name})
      Known Mechanisms: ${subtype.cellularMechanisms.join(', ')}
      Tested Compounds: $compoundNames
      
      Provide a JSON output containing:
      - efficacyScore (0.0 to 1.0)
      - toxicityScore (0.0 to 1.0)
      - synergyScore (0.0 to 1.0, if multiple compounds)
      - aiInterpretation (A detailed scientific explanation)
      - suggestedMechanismOfAction (How it works biologically)
      
      Respond ONLY with valid JSON.
    ''';

    try {
      final response = await http.post(
        Uri.parse(creds['baseUrl']!),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${creds['apiKey']}',
          'HTTP-Referer': 'https://github.com/medulloblastoma-nature-cure-ai', 
          'X-Title': 'Medulloblastoma AI Lab', 
        },
        body: jsonEncode({
          'model': creds['modelName'],
          'messages': [
            {'role': 'user', 'content': prompt}
          ]
        }),
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final content = body['choices'][0]['message']['content'];
        final jsonMatch = RegExp(r'\{.*\}', dotAll: true).firstMatch(content);
        final resultJson = jsonDecode(jsonMatch?.group(0) ?? '{}');
        
        return InSilicoSimulationResult(
          id: const Uuid().v4(),
          timestamp: DateTime.now(),
          targetSubtype: subtype,
          testedCompounds: compounds,
          efficacyScore: resultJson['efficacyScore']?.toDouble() ?? 0.0,
          toxicityScore: resultJson['toxicityScore']?.toDouble() ?? 0.0,
          synergyScore: resultJson['synergyScore']?.toDouble() ?? 0.0,
          aiInterpretation: resultJson['aiInterpretation'] ?? 'Parsing error.',
          suggestedMechanismOfAction: resultJson['suggestedMechanismOfAction'] ?? 'Parsing error.',
        );
      } else {
        throw Exception("API Error: \${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Failed to perform LLM simulation: \$e");
    }
  }
}
