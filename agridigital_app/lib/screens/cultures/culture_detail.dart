import 'package:flutter/material.dart';
import 'package:agridigital_app/models/culture.dart';
import 'package:agridigital_app/models/parcelle.dart';
import 'package:agridigital_app/models/recolte.dart';
import 'package:agridigital_app/services/api_service.dart';
import 'culture_form.dart';
import '../recoltes/recolte_form.dart';

class CultureDetailScreen extends StatefulWidget {
  final int cultureId;
  final String cultureNom;

  const CultureDetailScreen({
    Key? key,
    required this.cultureId,
    required this.cultureNom,
  }) : super(key: key);

  @override
  _CultureDetailScreenState createState() => _CultureDetailScreenState();
}

class _CultureDetailScreenState extends State<CultureDetailScreen> {
  final ApiService apiService = ApiService();
  Culture? culture;
  Parcelle? parcelle;
  List<Recolte> recoltes = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCultureDetails();
  }

  Future<void> _loadCultureDetails() async {
    try {
      final results = await Future.wait([
        apiService.getCulture(widget.cultureId),
        apiService.getRecoltes(cultureId: widget.cultureId),
      ]);
      final Culture cultureData = results[0] as Culture;
      final List<Recolte> recoltesData = results[1] as List<Recolte>;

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

      if (!mounted) return;
      setState(() {
        culture = cultureData;
        parcelle = parcelleData;
        recoltes = recoltesData;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
      _showError('Erreur de chargement: $e');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _deleteRecolte(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Supprimer la récolte'),
        content: Text('Êtes-vous sûr de vouloir supprimer cette récolte ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await apiService.deleteRecolte(id);
                if (!mounted) return;
                Navigator.pop(context);
                await _loadCultureDetails(); // Recharger les détails
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Récolte supprimée avec succès'),
                    backgroundColor: Colors.green,
                  ),
                );
              } catch (e) {
                if (!mounted) return;
                _showError('Erreur de suppression: $e');
              }
            },
            child: Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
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

  Color _getQualiteColor(String qualite) {
    final colors = {
      'excellente': Colors.green,
      'bonne': Colors.lightGreen,
      'moyenne': Colors.orange,
      'mauvaise': Colors.red,
    };
    return colors[qualite] ?? Colors.grey;
  }

  Widget _buildInfoCard(
    String title,
    String value,
    IconData icon, {
    Color? color,
  }) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: (color ?? Colors.lightGreen).withOpacity(0.2),
          child: Icon(icon, color: color ?? Colors.lightGreen),
        ),
        title: Text(title, style: TextStyle(fontSize: 12, color: Colors.grey)),
        subtitle: Text(
          value,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text('Chargement...'),
          backgroundColor: Colors.lightGreen[800],
        ),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (culture == null) {
      return Scaffold(
        appBar: AppBar(title: Text('Erreur'), backgroundColor: Colors.red),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 60, color: Colors.red),
              SizedBox(height: 16),
              Text('Culture non trouvée', style: TextStyle(fontSize: 18)),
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
    // Sécurise la parcelle
    final safeParcelle =
        parcelle ??
        Parcelle(
          id: culture!.parcelleId,
          nom: 'Inconnue',
          superficie: 0,
          localisation: '',
          typeSol: 'argileux',
          dateCreation: DateTime.now(),
          dateMiseAJour: DateTime.now(),
        );

    final daysRemaining = culture!.dateRecoltePrevue
        .difference(DateTime.now())
        .inDays;
    final totalRecolte = recoltes.fold(
      0.0,
      (sum, recolte) => sum + recolte.quantite,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(culture!.nomPlante),
        backgroundColor: Colors.lightGreen[800],
        actions: [
          IconButton(
            icon: Icon(Icons.edit),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CultureFormScreen(
                  culture: culture,
                  parcelleId: culture!.parcelleId,
                  onSave: () {
                    _loadCultureDetails();
                    Navigator.pop(context); // Retour à l'écran détail
                  },
                ),
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadCultureDetails,
        child: ListView(
          padding: EdgeInsets.all(16),
          children: [
            // En-tête
            Card(
              color: Colors.lightGreen[50],
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: _getEtatColor(
                        culture!.etat,
                      ).withOpacity(0.2),
                      child: Icon(
                        Icons.spa,
                        size: 40,
                        color: _getEtatColor(culture!.etat),
                      ),
                    ),
                    SizedBox(height: 16),
                    Text(
                      culture!.nomPlante,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.lightGreen[900],
                      ),
                    ),
                    if (culture!.variete.isNotEmpty)
                      Text(
                        culture!.variete,
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      ),
                    SizedBox(height: 8),
                    Chip(
                      label: Text(
                        culture!.etatLabel,
                        style: TextStyle(color: Colors.white),
                      ),
                      backgroundColor: _getEtatColor(culture!.etat),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16),

            // Informations principales
            Text(
              'Informations',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.8,
              children: [
                _buildInfoCard(
                  'Parcelle',
                  safeParcelle.nom,
                  Icons.agriculture,
                  color: Colors.green,
                ),
                _buildInfoCard(
                  'Plantation',
                  culture!.datePlantationFormatted,
                  Icons.calendar_today,
                  color: Colors.blue,
                ),
                _buildInfoCard(
                  'Récolte prévue',
                  culture!.dateRecolteFormatted,
                  Icons.date_range,
                  color: Colors.orange,
                ),
                _buildInfoCard(
                  'Besoin en eau',
                  culture!.besoinEauLabel,
                  Icons.water_drop,
                  color: Colors.blue,
                ),
              ],
            ),
            SizedBox(height: 20),

            // Jours restants
            Card(
              color: daysRemaining <= 0
                  ? Colors.orange[50]
                  : daysRemaining <= 7
                  ? Colors.orange[50]
                  : Colors.lightGreen[50],
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      daysRemaining <= 0
                          ? Icons.warning
                          : daysRemaining <= 7
                          ? Icons.timer
                          : Icons.timelapse,
                      color: daysRemaining <= 0
                          ? Colors.orange
                          : daysRemaining <= 7
                          ? Colors.orange
                          : Colors.lightGreen,
                      size: 40,
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            daysRemaining <= 0
                                ? 'Récolte dépassée !'
                                : daysRemaining <= 7
                                ? 'Récolte imminente'
                                : 'Temps restant',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: daysRemaining <= 0
                                  ? Colors.orange[800]
                                  : daysRemaining <= 7
                                  ? Colors.orange[800]
                                  : Colors.lightGreen[800],
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            daysRemaining == 0
                                ? 'Aujourd\'hui'
                                : daysRemaining > 0
                                ? '$daysRemaining jour${daysRemaining > 1 ? "s" : ""} restant${daysRemaining > 1 ? "s" : ""}'
                                : '${-daysRemaining} jour${-daysRemaining > 1 ? "s" : ""} de retard',
                            style: TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),

            // Section Récoltes
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Récoltes',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Chip(
                  label: Text(
                    'Total: ${totalRecolte.toStringAsFixed(1)} kg',
                    style: TextStyle(color: Colors.white),
                  ),
                  backgroundColor: Colors.lightGreen[800],
                ),
              ],
            ),
            SizedBox(height: 12),

            if (recoltes.isEmpty)
              Card(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Column(
                    children: [
                      Icon(
                        Icons.eco_outlined,
                        size: 60,
                        color: Colors.grey[400],
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Aucune récolte enregistrée',
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Ajoutez votre première récolte',
                        style: TextStyle(color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ),
              )
            else
              Column(
                children: recoltes.map((recolte) {
                  return Card(
                    margin: EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: _getQualiteColor(
                          recolte.qualite,
                        ).withOpacity(0.2),
                        child: Icon(
                          Icons.eco,
                          color: _getQualiteColor(recolte.qualite),
                        ),
                      ),
                      title: Text(
                        '${recolte.quantiteFormatted} • ${recolte.qualiteLabel}',
                      ),
                      subtitle: Text('Le ${recolte.dateRecolteFormatted}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (recolte.prixVente != null)
                            Padding(
                              padding: EdgeInsets.only(right: 8),
                              child: Chip(
                                label: Text(recolte.prixVenteFormatted),
                                backgroundColor: Colors.green[50],
                                labelStyle: TextStyle(fontSize: 11),
                              ),
                            ),
                          IconButton(
                            icon: Icon(
                              Icons.delete,
                              size: 20,
                              color: Colors.grey[400],
                            ),
                            onPressed: () => _deleteRecolte(recolte.id!),
                          ),
                        ],
                      ),
                      onTap: () {
                        // Naviguer vers l'écran de modification de récolte
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => RecolteFormScreen(
                              recolte: recolte,
                              cultureId: culture!.id!,
                              onSave: _loadCultureDetails,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                }).toList(),
              ),
            SizedBox(height: 20),

            // Boutons d'action
            ElevatedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => RecolteFormScreen(
                    cultureId: culture!.id!,
                    cultureNom: culture!.nomPlante,
                    onSave: _loadCultureDetails,
                  ),
                ),
              ),
              icon: Icon(Icons.add),
              label: Text('Ajouter une récolte'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.lightGreen[800],
                padding: EdgeInsets.symmetric(vertical: 16),
                minimumSize: Size(double.infinity, 50),
              ),
            ),
            SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CultureFormScreen(
                    culture: culture,
                    parcelleId: culture!.parcelleId,
                    onSave: () {
                      _loadCultureDetails();
                      Navigator.pop(context);
                    },
                  ),
                ),
              ),
              icon: Icon(Icons.edit),
              label: Text('Modifier la culture'),
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 16),
                minimumSize: Size(double.infinity, 50),
                side: BorderSide(color: Colors.lightGreen[800]!),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
