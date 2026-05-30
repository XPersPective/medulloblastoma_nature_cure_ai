class NaturalCompound {
  final String id;
  final String name;
  final String pubChemCid;
  final String source; // e.g., "TCM", "Ayurveda", "Amazonian Botanicals"
  final String description;
  final List<String> knownTargets;
  final String molecularFormula;

  NaturalCompound({
    required this.id,
    required this.name,
    required this.pubChemCid,
    required this.source,
    required this.description,
    required this.knownTargets,
    required this.molecularFormula,
  });

  factory NaturalCompound.fromJson(Map<String, dynamic> json) {
    return NaturalCompound(
      id: json['id'],
      name: json['name'],
      pubChemCid: json['pubChemCid'] ?? '',
      source: json['source'] ?? '',
      description: json['description'] ?? '',
      knownTargets: List<String>.from(json['knownTargets'] ?? []),
      molecularFormula: json['molecularFormula'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'pubChemCid': pubChemCid,
      'source': source,
      'description': description,
      'knownTargets': knownTargets,
      'molecularFormula': molecularFormula,
    };
  }
}
