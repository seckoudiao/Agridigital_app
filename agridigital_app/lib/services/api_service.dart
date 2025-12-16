import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/parcelle.dart';
import '../models/culture.dart';
import '../models/recolte.dart';

class ApiService {
  // CHOISISSEZ UNE SEULE URL SELON VOTRE PLATEFORME :
  //static const String baseUrl = 'http://10.0.2.2:8000/api'; // Pour émulateur Android
  static const String baseUrl = 'http://localhost:8000/api'; // Pour Flutter web
  // static const String baseUrl = 'http://192.168.x.x:8000/api'; // Pour appareil physique

  bool _isLoading = false;

  final headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // ============ PARCELLES ============
  Future<List<Parcelle>> getParcelles() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/parcelles/'), 
        headers: headers
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Parcelle.fromJson(json)).toList();
      } else {
        throw Exception('Échec du chargement: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Erreur réseau: $e');
    }
  }

  Future<Parcelle> getParcelle(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/parcelles/$id/'), 
        headers: headers
      );
      
      if (response.statusCode == 200) {
        return Parcelle.fromJson(json.decode(response.body));
      } else {
        throw Exception('Échec du chargement: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur réseau: $e');
    }
  }

  Future<Parcelle> createParcelle(Parcelle parcelle) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/parcelles/'),
        headers: headers,
        body: json.encode(parcelle.toJson()),
      );
      
      if (response.statusCode == 201) {
        return Parcelle.fromJson(json.decode(response.body));
      } else {
        throw Exception('Échec de création: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Erreur réseau: $e');
    }
  }

  Future<Parcelle> updateParcelle(Parcelle parcelle) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/parcelles/${parcelle.id}/'),
        headers: headers,
        body: json.encode(parcelle.toJson()),
      );
      
      if (response.statusCode == 200) {
        return Parcelle.fromJson(json.decode(response.body));
      } else {
        throw Exception('Échec de mise à jour: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur réseau: $e');
    }
  }

  Future<void> deleteParcelle(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/parcelles/$id/'),
        headers: headers,
      );
      
      if (response.statusCode != 204) {
        throw Exception('Échec de suppression: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur réseau: $e');
    }
  }

  // ============ CULTURES ============
  Future<List<Culture>> getCultures({int? parcelleId}) async {
    try {
      String url = '$baseUrl/cultures/';
      if (parcelleId != null) {
        url += '?parcelle=$parcelleId';
      }
      
      final response = await http.get(Uri.parse(url), headers: headers);
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Culture.fromJson(json)).toList();
      } else {
        throw Exception('Échec du chargement: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur réseau: $e');
    }
  }

  Future<Culture> getCulture(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/cultures/$id/'), 
        headers: headers
      );
      
      if (response.statusCode == 200) {
        return Culture.fromJson(json.decode(response.body));
      } else {
        throw Exception('Échec du chargement: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur réseau: $e');
    }
  }

  Future<Culture> createCulture(Culture culture) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/cultures/'),
        headers: headers,
        body: json.encode(culture.toJson()),
      );
      
      if (response.statusCode == 201) {
        return Culture.fromJson(json.decode(response.body));
      } else {
        throw Exception('Échec de création: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Erreur réseau: $e');
    }
  }

  Future<Culture> updateCulture(Culture culture) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/cultures/${culture.id}/'),
        headers: headers,
        body: json.encode(culture.toJson()),
      );
      
      if (response.statusCode == 200) {
        return Culture.fromJson(json.decode(response.body));
      } else {
        throw Exception('Échec de mise à jour: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur réseau: $e');
    }
  }

  Future<void> deleteCulture(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/cultures/$id/'),
        headers: headers,
      );
      
      if (response.statusCode != 204) {
        throw Exception('Échec de suppression: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur réseau: $e');
    }
  }

  // ============ RECOLTES ============
  Future<List<Recolte>> getRecoltes({int? cultureId}) async {
    try {
      String url = '$baseUrl/recoltes/';
      if (cultureId != null) {
        url += '?culture=$cultureId';
      }
      
      final response = await http.get(Uri.parse(url), headers: headers);
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Recolte.fromJson(json)).toList();
      } else {
        throw Exception('Échec du chargement: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur réseau: $e');
    }
  }

  Future<Recolte> getRecolte(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/recoltes/$id/'), 
        headers: headers
      );
      
      if (response.statusCode == 200) {
        return Recolte.fromJson(json.decode(response.body));
      } else {
        throw Exception('Échec du chargement: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur réseau: $e');
    }
  }

  Future<Recolte> createRecolte(Recolte recolte) async {
    try {
      // CORRECTION: Préparation des données avec conversion robuste
      Map<String, dynamic> data = {
        'culture': recolte.cultureId,
        'quantite': recolte.quantite,
        'date_recolte': recolte.dateRecolte.toIso8601String().split('T')[0],
        'qualite': recolte.qualite,
        'commentaire': recolte.commentaire,
      };

      // Ajouter le prix seulement s'il existe
      if (recolte.prixVente != null) {
        data['prix_vente'] = recolte.prixVente!.toDouble();
      }

      final response = await http.post(
        Uri.parse('$baseUrl/recoltes/'),
        headers: headers,
        body: json.encode(data),
      );
      
      if (response.statusCode == 201) {
        return Recolte.fromJson(json.decode(response.body));
      } else {
        throw Exception('Échec de création: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Erreur réseau: $e');
    }
  }

  Future<Recolte> updateRecolte(Recolte recolte) async {
    try {
      // CORRECTION: Préparation des données avec conversion robuste
      Map<String, dynamic> data = {
        if (recolte.id != null) 'id': recolte.id,
        'culture': recolte.cultureId,
        'quantite': recolte.quantite,
        'date_recolte': recolte.dateRecolte.toIso8601String().split('T')[0],
        'qualite': recolte.qualite,
        'commentaire': recolte.commentaire,
      };

      // Ajouter le prix seulement s'il existe
      if (recolte.prixVente != null) {
        data['prix_vente'] = recolte.prixVente!.toDouble();
      }

      final response = await http.put(
        Uri.parse('$baseUrl/recoltes/${recolte.id}/'),
        headers: headers,
        body: json.encode(data),
      );
      
      if (response.statusCode == 200) {
        return Recolte.fromJson(json.decode(response.body));
      } else {
        throw Exception('Échec de mise à jour: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur réseau: $e');
    }
  }

  Future<void> deleteRecolte(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/recoltes/$id/'),
        headers: headers,
      );
      
      if (response.statusCode != 204) {
        throw Exception('Échec de suppression: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur réseau: $e');
    }
  }

  // ============ MÉTHODES UTILITAIRES ============
  
  Future<Map<String, dynamic>> checkConnection() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/parcelles/'),
        headers: headers,
      ).timeout(Duration(seconds: 5));
      
      return {
        'connected': response.statusCode == 200,
        'statusCode': response.statusCode,
        'message': response.statusCode == 200 
            ? 'Connecté à l\'API' 
            : 'Erreur: ${response.statusCode}',
      };
    } catch (e) {
      return {
        'connected': false,
        'error': e.toString(),
        'message': 'Impossible de se connecter à l\'API',
      };
    }
  }
  bool get isLoading => _isLoading;
  void setLoading(bool value) {
    _isLoading = value;
  }
}     
