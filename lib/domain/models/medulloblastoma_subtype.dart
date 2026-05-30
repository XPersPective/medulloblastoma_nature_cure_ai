enum SubtypeCategory {
  wnt,
  shh,
  group3,
  group4,
  unclassified
}

class MedulloblastomaSubtype {
  final String id;
  final String name;
  final SubtypeCategory category;
  final String description;
  final List<String> cellularMechanisms;
  final List<String> recentLiteratureIds; // PubMed or EuropePMC IDs

  MedulloblastomaSubtype({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.cellularMechanisms,
    this.recentLiteratureIds = const [],
  });

  factory MedulloblastomaSubtype.fromJson(Map<String, dynamic> json) {
    return MedulloblastomaSubtype(
      id: json['id'],
      name: json['name'],
      category: SubtypeCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => SubtypeCategory.unclassified,
      ),
      description: json['description'],
      cellularMechanisms: List<String>.from(json['cellularMechanisms'] ?? []),
      recentLiteratureIds: List<String>.from(json['recentLiteratureIds'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category.name,
      'description': description,
      'cellularMechanisms': cellularMechanisms,
      'recentLiteratureIds': recentLiteratureIds,
    };
  }
}
