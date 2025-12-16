class Recolte {
  int? id;
  int cultureId;
  double quantite;
  DateTime dateRecolte;
  String qualite;
  String commentaire;
  double? prixVente;
  String? cultureNom; // Pour l'affichage seulement

  Recolte({
    this.id,
    required this.cultureId,
    required this.quantite,
    required this.dateRecolte,
    required this.qualite,
    this.commentaire = '',
    this.prixVente,
    this.cultureNom,
  });

  factory Recolte.fromJson(Map<String, dynamic> json) {
    // CORRECTION: Gestion robuste du prix (String ou num)
    double? parsePrixVente(dynamic value) {
      if (value == null) return null;
      if (value is num) {
        return value.toDouble();
      } else if (value is String) {
        return double.tryParse(value);
      }
      return null;
    }

    return Recolte(
      id: json['id'],
      cultureId: json['culture'] is int ? json['culture'] : int.tryParse(json['culture'].toString()) ?? 0,
      quantite: (json['quantite'] is num) 
          ? (json['quantite'] as num).toDouble() 
          : double.tryParse(json['quantite'].toString()) ?? 0.0,
      dateRecolte: DateTime.parse(json['date_recolte']),
      qualite: json['qualite']?.toString() ?? 'moyenne',
      commentaire: json['commentaire']?.toString() ?? '',
      prixVente: parsePrixVente(json['prix_vente']),
      cultureNom: json['culture_nom']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    // CORRECTION: S'assurer que tous les nombres sont bien des num
    return {
      if (id != null) 'id': id,
      'culture': cultureId,
      'quantite': quantite,
      'date_recolte': dateRecolte.toIso8601String().split('T')[0],
      'qualite': qualite,
      'commentaire': commentaire,
      if (prixVente != null) 'prix_vente': prixVente,
    };
  }

  String get quantiteFormatted => '${quantite.toStringAsFixed(1)} kg';
  String get dateRecolteFormatted => '${dateRecolte.day}/${dateRecolte.month}/${dateRecolte.year}';
  
  String get qualiteLabel {
    final labels = {
      'excellente': 'Excellente',
      'bonne': 'Bonne',
      'moyenne': 'Moyenne',
      'mauvaise': 'Mauvaise',
    };
    return labels[qualite] ?? qualite;
  }
  
  String get prixVenteFormatted => prixVente != null 
      ? '${prixVente!.toStringAsFixed(0)} FCFA' 
      : 'Non défini';
}