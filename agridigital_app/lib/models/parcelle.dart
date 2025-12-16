class Parcelle {
  int? id;
  String nom;
  double superficie;
  String localisation;
  String typeSol;
  DateTime dateCreation;
  DateTime dateMiseAJour;

  Parcelle({
    this.id,
    required this.nom,
    required this.superficie,
    required this.localisation,
    required this.typeSol,
    required this.dateCreation,
    required this.dateMiseAJour,
  });

  factory Parcelle.fromJson(Map<String, dynamic> json) {
    return Parcelle(
      id: json['id'],
      nom: json['nom'] ?? '',
      superficie: (json['superficie'] as num?)?.toDouble() ?? 0.0,
      localisation: json['localisation'] ?? '',
      typeSol: json['type_sol'] ?? 'argileux',
      dateCreation: DateTime.parse(json['date_creation']),
      dateMiseAJour: DateTime.parse(json['date_mise_a_jour']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'nom': nom,
      'superficie': superficie,
      'localisation': localisation,
      'type_sol': typeSol,
      'date_creation': dateCreation.toIso8601String(),
      'date_mise_a_jour': dateMiseAJour.toIso8601String(),
    };
  }

  String get superficieFormatted => '${superficie.toStringAsFixed(2)} ha';
  String get typeSolLabel {
    final labels = {
      'argileux': 'Argileux',
      'sableux': 'Sableux',
      'limoneux': 'Limoneux',
      'tourbeux': 'Tourbeux',
    };
    return labels[typeSol] ?? typeSol;
  }
}