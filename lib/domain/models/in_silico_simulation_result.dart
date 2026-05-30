import 'medulloblastoma_subtype.dart';
import 'natural_compound.dart';

class InSilicoSimulationResult {
  final String id;
  final DateTime timestamp;
  final MedulloblastomaSubtype targetSubtype;
  final List<NaturalCompound> testedCompounds;
  
  // AI-predicted metrics (0.0 to 1.0)
  final double efficacyScore; 
  final double toxicityScore;
  final double synergyScore; // Only applicable if multiple compounds are tested
  
  // LLM generated interpretation
  final String aiInterpretation;
  final String suggestedMechanismOfAction;

  InSilicoSimulationResult({
    required this.id,
    required this.timestamp,
    required this.targetSubtype,
    required this.testedCompounds,
    required this.efficacyScore,
    required this.toxicityScore,
    this.synergyScore = 0.0,
    required this.aiInterpretation,
    required this.suggestedMechanismOfAction,
  });

  factory InSilicoSimulationResult.fromJson(Map<String, dynamic> json) {
    return InSilicoSimulationResult(
      id: json['id'],
      timestamp: DateTime.parse(json['timestamp']),
      targetSubtype: MedulloblastomaSubtype.fromJson(json['targetSubtype']),
      testedCompounds: (json['testedCompounds'] as List)
          .map((c) => NaturalCompound.fromJson(c))
          .toList(),
      efficacyScore: json['efficacyScore']?.toDouble() ?? 0.0,
      toxicityScore: json['toxicityScore']?.toDouble() ?? 0.0,
      synergyScore: json['synergyScore']?.toDouble() ?? 0.0,
      aiInterpretation: json['aiInterpretation'] ?? '',
      suggestedMechanismOfAction: json['suggestedMechanismOfAction'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'targetSubtype': targetSubtype.toJson(),
      'testedCompounds': testedCompounds.map((c) => c.toJson()).toList(),
      'efficacyScore': efficacyScore,
      'toxicityScore': toxicityScore,
      'synergyScore': synergyScore,
      'aiInterpretation': aiInterpretation,
      'suggestedMechanismOfAction': suggestedMechanismOfAction,
    };
  }
}
