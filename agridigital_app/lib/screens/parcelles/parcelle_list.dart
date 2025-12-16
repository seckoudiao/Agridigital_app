import 'package:flutter/material.dart';
import 'package:agridigital_app/models/parcelle.dart';
import 'package:agridigital_app/services/api_service.dart';
import 'package:agridigital_app/utils/transitions.dart';
import 'parcelle_form.dart';
import 'parcelle_detail.dart';

class ParcelleListScreen extends StatefulWidget {
  @override
  _ParcelleListScreenState createState() => _ParcelleListScreenState();
}

class _ParcelleListScreenState extends State<ParcelleListScreen> {
  final ApiService apiService = ApiService();
  List<Parcelle> parcelles = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadParcelles();
  }

  Future<void> _loadParcelles() async {
    try {
      final data = await apiService.getParcelles();
      setState(() {
        parcelles = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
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

  void _deleteParcelle(int id) async {
    try {
      await apiService.deleteParcelle(id);
      _loadParcelles();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Parcelle supprimée avec succès'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      _showError('Erreur de suppression: $e');
    }
  }

  void _confirmDelete(int id, String nom) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Confirmer la suppression'),
        content: Text('Supprimer la parcelle "$nom"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteParcelle(id);
            },
            child: Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildParcelleCard(Parcelle parcelle) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 3,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.green[100],
          child: Icon(Icons.agriculture, color: Colors.green[800]),
        ),
        title: Text(
          parcelle.nom,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4),
            Text('${parcelle.superficieFormatted} • ${parcelle.typeSolLabel}'),
            Text(parcelle.localisation),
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
                  ParcelleFormScreen(
                    parcelle: parcelle,
                    onSave: _loadParcelles,
                  ),
                ),
              ),
            ),
            IconButton(
              icon: Icon(Icons.delete, color: Colors.red),
              onPressed: () => _confirmDelete(parcelle.id!, parcelle.nom),
            ),
          ],
        ),
        onTap: () => Navigator.push(
          context,
          CustomTransitions.fadeTransition(
            ParcelleDetailScreen(parcelleId: parcelle.id!),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mes Parcelles Agricoles'),
        backgroundColor: Colors.green[800],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : parcelles.isEmpty
              ? RefreshIndicator(
                  onRefresh: _loadParcelles,
                  child: SingleChildScrollView(
                    physics: AlwaysScrollableScrollPhysics(),
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.8,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.agriculture, size: 80, color: Colors.grey),
                            SizedBox(height: 16),
                            Text(
                              'Aucune parcelle trouvée',
                              style: TextStyle(fontSize: 18, color: Colors.grey),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Ajoutez votre première parcelle',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadParcelles,
                  child: ListView.builder(
                    itemCount: parcelles.length,
                    itemBuilder: (context, index) => _buildParcelleCard(parcelles[index]),
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          CustomTransitions.zoomTransition(
            ParcelleFormScreen(onSave: _loadParcelles),
          ),
        ),
        child: Icon(Icons.add),
        backgroundColor: Colors.green[800],
      ),
    );
  }
}