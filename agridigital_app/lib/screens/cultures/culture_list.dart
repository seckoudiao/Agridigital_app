import 'package:flutter/material.dart';
import 'package:agridigital_app/models/culture.dart';
import 'package:agridigital_app/models/parcelle.dart';
import 'package:agridigital_app/services/api_service.dart';
import 'package:agridigital_app/utils/transitions.dart';
import 'culture_form.dart';
import 'culture_detail.dart';

class CultureListScreen extends StatefulWidget {
  final int? parcelleId;
  final String? parcelleNom;

  CultureListScreen({this.parcelleId, this.parcelleNom});

  @override
  _CultureListScreenState createState() => _CultureListScreenState();
}

class _CultureListScreenState extends State<CultureListScreen> {
  final ApiService apiService = ApiService();
  List<Culture> cultures = [];
  List<Parcelle> parcelles = [];
  bool isLoading = true;
  String? _selectedParcelleFilter;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final results = await Future.wait([
        apiService.getCultures(parcelleId: widget.parcelleId),
        apiService.getParcelles(),
      ]);
      
      setState(() {
        cultures = results[0] as List<Culture>;
        parcelles = results[1] as List<Parcelle>;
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

  List<Culture> get _filteredCultures {
    if (_selectedParcelleFilter == null || _selectedParcelleFilter == 'all') {
      return cultures;
    }
    final parcelleId = int.tryParse(_selectedParcelleFilter!);
    return cultures.where((c) => c.parcelleId == parcelleId).toList();
  }

  Widget _buildCultureCard(Culture culture) {
    final parcelle = parcelles.firstWhere(
      (p) => p.id == culture.parcelleId,
      orElse: () => Parcelle(
        id: culture.parcelleId,
        nom: 'Inconnue',
        superficie: 0,
        localisation: '',
        typeSol: 'argileux',
        dateCreation: DateTime.now(),
        dateMiseAJour: DateTime.now(),
      ),
    );
    
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.lightGreen[100],
          child: Icon(Icons.spa, color: Colors.lightGreen[800]),
        ),
        title: Text(
          '${culture.nomPlante} ${culture.variete.isNotEmpty ? '(${culture.variete})' : ''}',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4),
            Text('Parcelle: ${parcelle.nom}'),
            Text('État: ${culture.etatLabel} • Eau: ${culture.besoinEauLabel}'),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.edit, color: Colors.blue),
              onPressed: () => Navigator.push(
                context,
                CustomTransitions.slideTransition(
                  CultureFormScreen(
                    culture: culture,
                    parcelleId: culture.parcelleId,
                    onSave: _loadData,
                  ),
                ),
              ),
            ),
            IconButton(
              icon: Icon(Icons.delete, color: Colors.red),
              onPressed: () => _showDeleteDialog(culture),
            ),
          ],
        ),
        onTap: () => Navigator.push(
          context,
          CustomTransitions.fadeTransition(
            CultureDetailScreen(
              cultureId: culture.id!,
              cultureNom: '${culture.nomPlante} ${culture.variete}',
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog(Culture culture) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Supprimer la culture'),
        content: Text('Supprimer "${culture.nomPlante}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await apiService.deleteCulture(culture.id!);
                _loadData();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Culture supprimée avec succès'),
                    backgroundColor: Colors.green,
                  ),
                );
              } catch (e) {
                _showError('Erreur de suppression: $e');
              }
            },
            child: Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: widget.parcelleNom != null 
            ? Text('Cultures: ${widget.parcelleNom}')
            : Text('Mes Cultures'),
        backgroundColor: Colors.lightGreen[800],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : _filteredCultures.isEmpty
              ? RefreshIndicator(
                  onRefresh: _loadData,
                  child: SingleChildScrollView(
                    physics: AlwaysScrollableScrollPhysics(),
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.8,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.spa, size: 80, color: Colors.grey),
                            SizedBox(height: 16),
                            Text('Aucune culture trouvée', style: TextStyle(fontSize: 18)),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _loadData,
                        child: ListView.builder(
                          itemCount: _filteredCultures.length,
                          itemBuilder: (context, index) => _buildCultureCard(_filteredCultures[index]),
                        ),
                      ),
                    ),
                  ],
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          CustomTransitions.zoomTransition(
            CultureFormScreen(
              parcelleId: widget.parcelleId,
              onSave: _loadData,
            ),
          ),
        ),
        child: Icon(Icons.add),
        backgroundColor: Colors.lightGreen[800],
      ),
    );
  }
}