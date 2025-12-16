import 'package:flutter/material.dart';
import 'package:agridigital_app/models/recolte.dart';
import 'package:agridigital_app/models/culture.dart';
import 'package:agridigital_app/models/parcelle.dart';
import 'package:agridigital_app/services/api_service.dart';
import 'recolte_form.dart';

class RecolteDetailScreen extends StatefulWidget {
  final int recolteId;

  RecolteDetailScreen({required this.recolteId});

  @override
  _RecolteDetailScreenState createState() => _RecolteDetailScreenState();
}

class _RecolteDetailScreenState extends State<RecolteDetailScreen> {
  final ApiService apiService = ApiService();
  Recolte? recolte;
  Culture? culture;
  Parcelle? parcelle;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRecolteDetails();
  }

  Future<void> _loadRecolteDetails() async {
    try {
      final recolteData = await apiService.getRecolte(widget.recolteId);
      
      // Charger la culture associée
      final cultures = await apiService.getCultures();
      final cultureData = cultures.firstWhere(
        (c) => c.id == recolteData.cultureId,
        orElse: () => Culture(
          id: recolteData.cultureId,
          parcelleId: 0,
          nomPlante: 'Inconnue',
          datePlantation: DateTime.now(),
          dateRecoltePrevue: DateTime.now(),
          besoinEau: 'moyen',
        ),
      );

      // Charger la parcelle associée
      final parcelles = await apiService.getParcelles();
      final parcelleData = parcelles.firstWhere(
        (p) => p.id == cultureData.parcelleId,
        orElse: () => Parcelle(
          id: cultureData.parcelleId,
          nom: 'Inconnue',
          superficie: 0,
          localisation: '',
          typeSol: 'argileux',
          dateCreation: DateTime.now(),
          dateMiseAJour: DateTime.now(),
        ),
      );

      setState(() {
        recolte = recolteData;
        culture = cultureData;
        parcelle = parcelleData;
        isLoading = false;
      });
    } catch (e) {
      setState(() { isLoading = false; });
      _showError('Erreur de chargement: $e');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  Color _getQualiteColor(String qualite) {
    final colors = {
      'excellente': Colors.green,
      'bonne': Colors.lightGreen,
      'moyenne': Colors.orange,
      'mauvaise': Colors.red,
    };
    return colors[qualite] ?? Colors.grey;
  }

  Widget _buildInfoRow(String label, String value, IconData icon, {Color? color}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: (color ?? Colors.brown).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20, color: color ?? Colors.brown),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text('Chargement...'),
          backgroundColor: Colors.brown[800],
        ),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (recolte == null) {
      return Scaffold(
        appBar: AppBar(title: Text('Erreur'), backgroundColor: Colors.red),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 60, color: Colors.red),
              SizedBox(height: 16),
              Text('Récolte non trouvée', style: TextStyle(fontSize: 18)),
              SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Retour'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Récolte'),
        backgroundColor: Colors.brown[800],
        actions: [
          IconButton(
            icon: Icon(Icons.edit),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => RecolteFormScreen(
                  recolte: recolte,
                  cultureId: recolte!.cultureId,
                  onSave: () {
                    _loadRecolteDetails();
                    Navigator.pop(context);
                  },
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // En-tête
            Card(
              color: Colors.brown[50],
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: _getQualiteColor(recolte!.qualite).withOpacity(0.2),
                      child: Icon(
                        Icons.eco,
                        size: 40,
                        color: _getQualiteColor(recolte!.qualite),
                      ),
                    ),
                    SizedBox(height: 16),
                    Text(
                      recolte!.quantiteFormatted,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.brown[900],
                      ),
                    ),
                    SizedBox(height: 8),
                    Chip(
                      label: Text(
                        recolte!.qualiteLabel,
                        style: TextStyle(color: Colors.white),
                      ),
                      backgroundColor: _getQualiteColor(recolte!.qualite),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),

            // Informations principales
            Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Informations',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.brown[800],
                      ),
                    ),
                    SizedBox(height: 16),
                    
                    _buildInfoRow(
                      'Date de récolte',
                      recolte!.dateRecolteFormatted,
                      Icons.calendar_today,
                      color: Colors.blue,
                    ),
                    
                    Divider(),
                    
                    // Culture associée
                    _buildInfoRow(
                      'Culture',
                      '${culture?.nomPlante ?? 'Inconnue'}${culture != null && culture!.variete.isNotEmpty ? ' (${culture!.variete})' : ''}',
                      Icons.spa,
                      color: Colors.lightGreen,
                    ),
                    
                    // Parcelle associée
                    if (parcelle != null)
                      Column(
                        children: [
                          Divider(),
                          _buildInfoRow(
                            'Parcelle',
                            parcelle!.nom,
                            Icons.agriculture,
                            color: Colors.green,
                          ),
                        ],
                      ),
                    
                    // Prix de vente
                    if (recolte!.prixVente != null) ...[
                      Divider(),
                      _buildInfoRow(
                        'Prix de vente',
                        recolte!.prixVenteFormatted,
                        Icons.attach_money,
                        color: Colors.green,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),

            // Commentaire (si présent)
            if (recolte!.commentaire.isNotEmpty)
              Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.comment, color: Colors.brown),
                          SizedBox(width: 8),
                          Text(
                            'Commentaire',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.brown[800],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12),
                      Text(
                        recolte!.commentaire,
                        style: TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),

            // Informations complémentaires
            SizedBox(height: 20),
            Card(
              color: Colors.grey[50],
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Détails complémentaires',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[700],
                      ),
                    ),
                    SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        // Information sur la culture
                        if (culture != null)
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.lightGreen[50],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.lightGreen[100]!),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Culture',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.lightGreen[700],
                                  ),
                                ),
                                Text(
                                  culture!.nomPlante,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        
                        // Information sur la parcelle
                        if (parcelle != null)
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.green[50],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.green[100]!),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Parcelle',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.green[700],
                                  ),
                                ),
                                Text(
                                  parcelle!.nom,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        
                        // Information sur la qualité
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: _getQualiteColor(recolte!.qualite).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: _getQualiteColor(recolte!.qualite).withOpacity(0.2)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Qualité',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: _getQualiteColor(recolte!.qualite),
                                ),
                              ),
                              Text(
                                recolte!.qualiteLabel,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: _getQualiteColor(recolte!.qualite),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),

            // Boutons d'action
            ElevatedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => RecolteFormScreen(
                    recolte: recolte,
                    cultureId: recolte!.cultureId,
                    onSave: () {
                      _loadRecolteDetails();
                      Navigator.pop(context);
                    },
                  ),
                ),
              ),
              icon: Icon(Icons.edit),
              label: Text('Modifier cette récolte'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.brown[800],
                padding: EdgeInsets.symmetric(vertical: 16),
                minimumSize: Size(double.infinity, 50),
              ),
            ),
            SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context); // Retour à la liste
              },
              icon: Icon(Icons.arrow_back),
              label: Text('Retour à la liste'),
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 16),
                minimumSize: Size(double.infinity, 50),
                side: BorderSide(color: Colors.brown[800]!),
              ),
            ),
          ],
        ),
      ),
    );
  }
}