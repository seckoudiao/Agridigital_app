import 'package:flutter/material.dart';
import 'package:agridigital_app/models/parcelle.dart';
import 'package:agridigital_app/models/culture.dart';
import 'package:agridigital_app/models/recolte.dart';
import 'package:agridigital_app/services/api_service.dart';

class StatisticsScreen extends StatefulWidget {
  @override
  _StatisticsScreenState createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  final ApiService apiService = ApiService();
  List<Parcelle> parcelles = [];
  List<Culture> cultures = [];
  List<Recolte> recoltes = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final results = await Future.wait([
        apiService.getParcelles(),
        apiService.getCultures(),
        apiService.getRecoltes(),
      ]);
      setState(() {
        parcelles = results[0] as List<Parcelle>;
        cultures = results[1] as List<Culture>;
        recoltes = results[2] as List<Recolte>;
        isLoading = false;
      });
    } catch (e) {
      setState(() { isLoading = false; });
      print('Erreur chargement stats: $e');
    }
  }

  // Calculs statistiques
  double get _totalSuperficie {
    return parcelles.fold(0, (sum, parcelle) => sum + parcelle.superficie);
  }

  double get _totalRecolte {
    return recoltes.fold(0, (sum, recolte) => sum + recolte.quantite);
  }

  double? get _valeurTotale {
    if (recoltes.any((r) => r.prixVente != null)) {
      return recoltes.fold<double>(0.0, (sum, recolte) => sum + (recolte.prixVente ?? 0));
    }
    return null;
  }

  Map<String, int> get _culturesParEtat {
    final map = <String, int>{};
    for (var culture in cultures) {
      map[culture.etat] = (map[culture.etat] ?? 0) + 1;
    }
    return map;
  }

  Map<String, double> get _recoltesParQualite {
    final map = <String, double>{};
    for (var recolte in recoltes) {
      map[recolte.qualite] = (map[recolte.qualite] ?? 0) + recolte.quantite;
    }
    return map;
  }

  @override
   @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Statistiques Agricoles'),
        backgroundColor: Colors.blue[800],
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : RefreshIndicator(  // ← AJOUT DU PULL-TO-REFRESH
              onRefresh: _loadData,
              child: ListView(
                padding: EdgeInsets.all(16),
                children: [
                  // Carte Résumé
                  Card(
                    color: Colors.blue[50],
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Icon(Icons.analytics, size: 60, color: Colors.blue[800]),
                          SizedBox(height: 16),
                          Text(
                            'Aperçu Général',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue[900],
                            ),
                          ),
                          SizedBox(height: 20),
                          Wrap(
                            spacing: 20,
                            runSpacing: 20,
                            alignment: WrapAlignment.spaceAround,
                            children: [
                              _buildStatCard(
                                title: 'Parcelles',
                                value: parcelles.length.toString(),
                                icon: Icons.agriculture,
                                color: Colors.green,
                              ),
                              _buildStatCard(
                                title: 'Superficie totale',
                                value: '${_totalSuperficie.toStringAsFixed(1)} ha',
                                icon: Icons.square_foot,
                                color: Colors.orange,
                              ),
                              _buildStatCard(
                                title: 'Cultures',
                                value: cultures.length.toString(),
                                icon: Icons.spa,
                                color: Colors.lightGreen,
                              ),
                              _buildStatCard(
                                title: 'Récoltes totales',
                                value: '${_totalRecolte.toStringAsFixed(1)} kg',
                                icon: Icons.eco,
                                color: Colors.brown,
                              ),
                            ],
                          ),
                          if (_valeurTotale != null) ...[
                            SizedBox(height: 20),
                            _buildStatCard(
                              title: 'Valeur totale',
                              value: '${_valeurTotale!.toStringAsFixed(0)} FCFA',
                              icon: Icons.attach_money,
                              color: Colors.green,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 20),

                  // Répartition par type de sol
                  if (parcelles.isNotEmpty) ...[
                    _buildSectionTitle('Répartition par Type de Sol'),
                    Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          children: _buildSolDistribution(),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                  ],

                  // États des cultures
                  if (cultures.isNotEmpty) ...[
                    _buildSectionTitle('États des Cultures'),
                    Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          children: _buildEtatDistribution(),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                  ],

                  // Quantités par qualité
                  if (recoltes.isNotEmpty) ...[
                    _buildSectionTitle('Quantités par Qualité'),
                    Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          children: _buildQualiteDistribution(),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8, left: 8),
      child: Text(
        title,
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      width: 140,
      child: Card(
        color: color.withOpacity(0.1),
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Column(
            children: [
              CircleAvatar(
                backgroundColor: color.withOpacity(0.2),
                child: Icon(icon, color: color),
              ),
              SizedBox(height: 8),
              Text(
                value,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 4),
              Text(
                title,
                style: TextStyle(fontSize: 12, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildSolDistribution() {
    final solCount = <String, int>{};
    for (var parcelle in parcelles) {
      solCount[parcelle.typeSol] = (solCount[parcelle.typeSol] ?? 0) + 1;
    }

    return solCount.entries.map((entry) {
      final percentage = (entry.value / parcelles.length * 100).round();
      return Padding(
        padding: EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Text(_getSolLabel(entry.key)),
            ),
            Expanded(
              flex: 5,
              child: LinearProgressIndicator(
                value: entry.value / parcelles.length,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(_getSolColor(entry.key)),
              ),
            ),
            Expanded(
              flex: 1,
              child: Padding(
                padding: EdgeInsets.only(left: 8),
                child: Text('$percentage%', textAlign: TextAlign.right),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  List<Widget> _buildEtatDistribution() {
    return _culturesParEtat.entries.map((entry) {
      return ListTile(
        leading: CircleAvatar(
          backgroundColor: _getEtatColor(entry.key).withOpacity(0.2),
          child: Icon(Icons.circle, color: _getEtatColor(entry.key), size: 12),
        ),
        title: Text(_getEtatLabel(entry.key)),
        trailing: Chip(
          label: Text('${entry.value}'),
          backgroundColor: _getEtatColor(entry.key).withOpacity(0.1),
        ),
      );
    }).toList();
  }

  List<Widget> _buildQualiteDistribution() {
    return _recoltesParQualite.entries.map((entry) {
      return ListTile(
        leading: CircleAvatar(
          backgroundColor: _getQualiteColor(entry.key).withOpacity(0.2),
          child: Icon(Icons.circle, color: _getQualiteColor(entry.key), size: 12),
        ),
        title: Text(_getQualiteLabel(entry.key)),
        subtitle: Text('${entry.value.toStringAsFixed(1)} kg'),
        trailing: Chip(
          label: Text('${((entry.value / _totalRecolte) * 100).round()}%'),
          backgroundColor: _getQualiteColor(entry.key).withOpacity(0.1),
        ),
      );
    }).toList();
  }

  // Helper methods
  String _getSolLabel(String sol) {
    final labels = {
      'argileux': 'Argileux',
      'sableux': 'Sableux',
      'limoneux': 'Limoneux',
      'tourbeux': 'Tourbeux',
    };
    return labels[sol] ?? sol;
  }

  Color _getSolColor(String sol) {
    final colors = {
      'argileux': Colors.brown,
      'sableux': Colors.yellow[700]!,
      'limoneux': Colors.lightGreen,
      'tourbeux': Colors.deepOrange,
    };
    return colors[sol] ?? Colors.grey;
  }

  String _getEtatLabel(String etat) {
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

  Color _getEtatColor(String etat) {
    final colors = {
      'semis': Colors.blue,
      'levée': Colors.green,
      'croissance': Colors.lightGreen,
      'floraison': Colors.purple,
      'maturation': Colors.orange,
      'recolte': Colors.red,
    };
    return colors[etat] ?? Colors.grey;
  }

  String _getQualiteLabel(String qualite) {
    final labels = {
      'excellente': 'Excellente',
      'bonne': 'Bonne',
      'moyenne': 'Moyenne',
      'mauvaise': 'Mauvaise',
    };
    return labels[qualite] ?? qualite;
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
}