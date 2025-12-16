class Culture {
  int? id;
  int parcelleId;
  String nomPlante;
  String variete;
  DateTime datePlantation;
  DateTime dateRecoltePrevue;
  String etat;
  String besoinEau;
  String? parcelleNom; // Pour l'affichage seulement

  Culture({
    this.id,
    required this.parcelleId,
    required this.nomPlante,
    this.variete = '',
    required this.datePlantation,
    required this.dateRecoltePrevue,
    this.etat = 'semis',
    required this.besoinEau,
    this.parcelleNom,
  });

  factory Culture.fromJson(Map<String, dynamic> json) {
    return Culture(
      id: json['id'],
      parcelleId: json['parcelle'],
      nomPlante: json['nom_plante'] ?? '',
      variete: json['variete'] ?? '',
      datePlantation: DateTime.parse(json['date_plantation']),
      dateRecoltePrevue: DateTime.parse(json['date_recolte_prevue']),
      etat: json['etat'] ?? 'semis',
      besoinEau: json['besoin_eau'] ?? 'moyen',
      parcelleNom: json['parcelle_nom'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'parcelle': parcelleId,
      'nom_plante': nomPlante,
      'variete': variete,
      'date_plantation': datePlantation.toIso8601String().split('T')[0],
      'date_recolte_prevue': dateRecoltePrevue.toIso8601String().split('T')[0],
      'etat': etat,
      'besoin_eau': besoinEau,
    };
  }

  String get datePlantationFormatted => '${datePlantation.day}/${datePlantation.month}/${datePlantation.year}';
  String get dateRecolteFormatted => '${dateRecoltePrevue.day}/${dateRecoltePrevue.month}/${dateRecoltePrevue.year}';
  
  String get etatLabel {
    final labels = {
      'semis': 'Semis',
      'levée': 'Levée',
      'croissance': 'Croissance',
      'floraison': 'Floraison',
      'maturation': 'Maturation',
      'recolte': 'Prête à récolter',
    };
    return labels[etat] ?? etat;
  }
  
  String get besoinEauLabel {
    final labels = {
      'faible': 'Faible',
      'moyen': 'Moyen',
      'eleve': 'Élevé',
    };
    return labels[besoinEau] ?? besoinEau;
  }
}