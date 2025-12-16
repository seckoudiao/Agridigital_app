import 'package:flutter/material.dart';
import 'package:agridigital_app/models/recolte.dart';
import 'package:agridigital_app/models/culture.dart';
import 'package:agridigital_app/services/api_service.dart';
import 'package:agridigital_app/utils/transitions.dart';
import 'recolte_form.dart';
import 'recolte_detail.dart';

class RecolteListScreen extends StatefulWidget {
  final int? cultureId;
  final String? cultureNom;

  RecolteListScreen({this.cultureId, this.cultureNom});

  @override
  _RecolteListScreenState createState() => _RecolteListScreenState();
}

class _RecolteListScreenState extends State<RecolteListScreen> {
  final ApiService apiService = ApiService();
  List<Recolte> recoltes = [];
  List<Culture> cultures = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final [recoltesData, culturesData] = await Future.wait([
        apiService.getRecoltes(cultureId: widget.cultureId),
        apiService.getCultures(),
      ]);
      
      setState(() {
        recoltes = recoltesData as List<Recolte>;
        cultures = culturesData as List<Culture>;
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

  Widget _buildRecolteCard(Recolte recolte) {
    final culture = cultures.firstWhere(
      (c) => c.id == recolte.cultureId,
      orElse: () => Culture(
        id: recolte.cultureId,
        parcelleId: 0,
        nomPlante: 'Inconnue',
        datePlantation: DateTime.now(),
        dateRecoltePrevue: DateTime.now(),
        besoinEau: 'moyen',
      ),
    );
    
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 2,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.brown[100],
          child: Icon(Icons.eco, color: Colors.brown[800]),
        ),
        title: Text(
          recolte.quantiteFormatted,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4),
            Text('${culture.nomPlante}${culture.variete.isNotEmpty ? ' (${culture.variete})' : ''}'),
            Text('Le ${recolte.dateRecolteFormatted} • ${recolte.qualiteLabel}'),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.edit, size: 20, color: Colors.blue),
              onPressed: () => Navigator.push(
                context,
                CustomTransitions.slideTransition(
                  RecolteFormScreen(
                    recolte: recolte,
                    cultureId: recolte.cultureId,
                    onSave: _loadData,
                  ),
                ),
              ),
            ),
            IconButton(
              icon: Icon(Icons.delete, size: 20, color: Colors.red),
              onPressed: () => _showDeleteDialog(recolte),
            ),
          ],
        ),
        onTap: () => Navigator.push(
          context,
          CustomTransitions.fadeTransition(
            RecolteDetailScreen(recolteId: recolte.id!),
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog(Recolte recolte) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Supprimer la récolte'),
        content: Text('Supprimer ${recolte.quantiteFormatted} ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await apiService.deleteRecolte(recolte.id!);
                _loadData();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Récolte supprimée avec succès'),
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
        title: widget.cultureNom != null 
            ? Text('Récoltes: ${widget.cultureNom}')
            : Text('Mes Récoltes'),
        backgroundColor: Colors.brown[800],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : recoltes.isEmpty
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
                            Icon(Icons.eco_outlined, size: 80, color: Colors.grey),
                            SizedBox(height: 16),
                            Text(
                              'Aucune récolte trouvée',
                              style: TextStyle(fontSize: 18, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: ListView.builder(
                    itemCount: recoltes.length,
                    itemBuilder: (context, index) => _buildRecolteCard(recoltes[index]),
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          CustomTransitions.zoomTransition(
            RecolteFormScreen(
              cultureId: widget.cultureId,
              cultureNom: widget.cultureNom,
              onSave: _loadData,
            ),
          ),
        ),
        child: Icon(Icons.add),
        backgroundColor: Colors.brown[800],
      ),
    );
  }
}