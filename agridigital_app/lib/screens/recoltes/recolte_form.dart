import 'package:flutter/material.dart';
import 'package:agridigital_app/models/recolte.dart';
import 'package:agridigital_app/models/culture.dart';
import 'package:agridigital_app/services/api_service.dart';

class RecolteFormScreen extends StatefulWidget {
  final Recolte? recolte;
  final int? cultureId;
  final String? cultureNom;
  final Function onSave;

  RecolteFormScreen({this.recolte, this.cultureId, this.cultureNom, required this.onSave});

  @override
  _RecolteFormScreenState createState() => _RecolteFormScreenState();
}

class _RecolteFormScreenState extends State<RecolteFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService apiService = ApiService();

  // Contrôleurs
  final TextEditingController _quantiteController = TextEditingController();
  final TextEditingController _commentaireController = TextEditingController();
  final TextEditingController _prixVenteController = TextEditingController();
  
  // Données
  List<Culture> cultures = [];
  DateTime _dateRecolte = DateTime.now();
  String _selectedQualite = 'moyenne';
  int? _selectedCultureId;
  bool _isLoading = true;
  bool _hasPrixVente = false;

  @override
  void initState() {
    super.initState();
    _selectedCultureId = widget.cultureId;
    _loadCultures();
  }

  Future<void> _loadCultures() async {
    try {
      final data = await apiService.getCultures();
      setState(() {
        cultures = data;
        _isLoading = false;
      });
      
      // Initialiser les valeurs si on modifie une récolte existante
      if (widget.recolte != null) {
        _quantiteController.text = widget.recolte!.quantite.toString();
        _commentaireController.text = widget.recolte!.commentaire;
        _dateRecolte = widget.recolte!.dateRecolte;
        _selectedQualite = widget.recolte!.qualite;
        _selectedCultureId = widget.recolte!.cultureId;
        _hasPrixVente = widget.recolte!.prixVente != null;
        if (_hasPrixVente) {
          _prixVenteController.text = widget.recolte!.prixVente!.toStringAsFixed(0);
        }
      } else if (_selectedCultureId == null && cultures.isNotEmpty) {
        // Par défaut, première culture
        _selectedCultureId = cultures.first.id;
      }
    } catch (e) {
      setState(() { _isLoading = false; });
      _showError('Erreur de chargement des cultures: $e');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 3),
      ),
    );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCultureId == null) {
      _showError('Veuillez sélectionner une culture');
      return;
    }

    try {
      final recolte = Recolte(
        id: widget.recolte?.id,
        cultureId: _selectedCultureId!,
        quantite: double.parse(_quantiteController.text.trim()),
        dateRecolte: _dateRecolte,
        qualite: _selectedQualite,
        commentaire: _commentaireController.text.trim(),
        prixVente: _hasPrixVente && _prixVenteController.text.isNotEmpty
            ? double.parse(_prixVenteController.text.trim())
            : null,
      );

      if (widget.recolte == null) {
        await apiService.createRecolte(recolte);
      } else {
        await apiService.updateRecolte(recolte);
      }

      widget.onSave();
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.recolte == null
                ? 'Récolte enregistrée avec succès'
                : 'Récolte mise à jour avec succès',
          ),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      _showError('Erreur: $e');
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dateRecolte,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      locale: Locale('fr', 'FR'),
    );
    
    if (picked != null) {
      setState(() {
        _dateRecolte = picked;
      });
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.recolte == null ? 'Nouvelle Récolte' : 'Modifier Récolte'),
        backgroundColor: Colors.brown[800],
        actions: [
          if (!_isLoading && widget.recolte != null)
            IconButton(
              icon: Icon(Icons.delete),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text('Supprimer la récolte'),
                    content: Text('Êtes-vous sûr de vouloir supprimer cette récolte de ${_quantiteController.text} kg ?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text('Annuler'),
                      ),
                      TextButton(
                        onPressed: () async {
                          try {
                            await apiService.deleteRecolte(widget.recolte!.id!);
                            Navigator.pop(context); // Fermer la dialog
                            Navigator.pop(context); // Fermer l'écran formulaire
                            widget.onSave();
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
              },
            ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Sélection de la culture (si on n'est pas déjà dans une culture)
                    if (widget.cultureId == null) ...[
                      DropdownButtonFormField<int>(
                        value: _selectedCultureId,
                        decoration: InputDecoration(
                          labelText: 'Culture*',
                          prefixIcon: Icon(Icons.spa),
                          border: OutlineInputBorder(),
                          hintText: 'Sélectionnez une culture',
                        ),
                        items: cultures.map((culture) {
                          return DropdownMenuItem<int>(
                            value: culture.id,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(culture.nomPlante),
                                if (culture.variete.isNotEmpty)
                                  Text(
                                    culture.variete,
                                    style: TextStyle(fontSize: 12, color: Colors.grey),
                                  ),
                              ],
                            ),
                          );
                        }).toList(),
                        validator: (value) {
                          if (value == null) return 'Veuillez sélectionner une culture';
                          return null;
                        },
                        onChanged: (value) {
                          setState(() {
                            _selectedCultureId = value;
                          });
                        },
                        isExpanded: true,
                      ),
                      SizedBox(height: 16),
                    ] else ...[
                      // Afficher la culture sélectionnée (non modifiable)
                      TextFormField(
                        enabled: false,
                        initialValue: widget.cultureNom ?? 'Culture',
                        decoration: InputDecoration(
                          labelText: 'Culture',
                          prefixIcon: Icon(Icons.spa),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.grey[100],
                        ),
                      ),
                      SizedBox(height: 16),
                    ],

                    // Quantité
                    TextFormField(
                      controller: _quantiteController,
                      decoration: InputDecoration(
                        labelText: 'Quantité (kg)*',
                        prefixIcon: Icon(Icons.scale),
                        border: OutlineInputBorder(),
                        hintText: 'Ex: 12.5',
                        suffixText: 'kg',
                      ),
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'La quantité est requise';
                        }
                        final val = double.tryParse(value.trim());
                        if (val == null) {
                          return 'Veuillez entrer un nombre valide';
                        }
                        if (val <= 0) {
                          return 'La quantité doit être supérieure à 0';
                        }
                        if (val > 10000) {
                          return 'Quantité trop élevée';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),

                    // Date de récolte
                    InkWell(
                      onTap: () => _selectDate(context),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Date de récolte*',
                          prefixIcon: Icon(Icons.calendar_today),
                          border: OutlineInputBorder(),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(_formatDate(_dateRecolte)),
                            Icon(Icons.calendar_month, color: Colors.grey),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 16),

                    // Qualité
                    DropdownButtonFormField<String>(
                      value: _selectedQualite,
                      decoration: InputDecoration(
                        labelText: 'Qualité*',
                        prefixIcon: Icon(Icons.emoji_events),
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'excellente',
                          child: Row(
                            children: [
                              Icon(Icons.star, color: Colors.green),
                              SizedBox(width: 8),
                              Text('Excellente'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'bonne',
                          child: Row(
                            children: [
                              Icon(Icons.star_half, color: Colors.lightGreen),
                              SizedBox(width: 8),
                              Text('Bonne'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'moyenne',
                          child: Row(
                            children: [
                              Icon(Icons.star_border, color: Colors.orange),
                              SizedBox(width: 8),
                              Text('Moyenne'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'mauvaise',
                          child: Row(
                            children: [
                              Icon(Icons.warning, color: Colors.red),
                              SizedBox(width: 8),
                              Text('Mauvaise'),
                            ],
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedQualite = value;
                          });
                        }
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez sélectionner une qualité';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),

                    // Commentaire
                    TextFormField(
                      controller: _commentaireController,
                      decoration: InputDecoration(
                        labelText: 'Commentaire (optionnel)',
                        prefixIcon: Icon(Icons.comment),
                        border: OutlineInputBorder(),
                        hintText: 'Notes, observations...',
                      ),
                      maxLines: 3,
                      textCapitalization: TextCapitalization.sentences,
                    ),
                    SizedBox(height: 16),

                    // Prix de vente (optionnel)
                    Card(
                      color: Colors.grey[50],
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Checkbox(
                                  value: _hasPrixVente,
                                  onChanged: (value) {
                                    setState(() {
                                      _hasPrixVente = value ?? false;
                                      if (!_hasPrixVente) {
                                        _prixVenteController.clear();
                                      }
                                    });
                                  },
                                ),
                                Text(
                                  'Prix de vente',
                                  style: TextStyle(fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                            if (_hasPrixVente) ...[
                              SizedBox(height: 12),
                              TextFormField(
                                controller: _prixVenteController,
                                decoration: InputDecoration(
                                  labelText: 'Montant (FCFA)',
                                  prefixIcon: Icon(Icons.attach_money),
                                  border: OutlineInputBorder(),
                                  hintText: 'Ex: 15000',
                                  suffixText: 'FCFA',
                                ),
                                keyboardType: TextInputType.number,
                                validator: _hasPrixVente ? (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Le prix est requis';
                                  }
                                  final val = double.tryParse(value.trim());
                                  if (val == null) {
                                    return 'Veuillez entrer un nombre valide';
                                  }
                                  if (val < 0) {
                                    return 'Le prix ne peut pas être négatif';
                                  }
                                  if (val > 10000000) {
                                    return 'Prix trop élevé';
                                  }
                                  return null;
                                } : null,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 24),

                    // Informations supplémentaires
                    Card(
                      color: Colors.brown[50],
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Résumé',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.brown[800],
                              ),
                            ),
                            SizedBox(height: 8),
                            if (_quantiteController.text.isNotEmpty)
                              Text(
                                '• Quantité: ${_quantiteController.text} kg',
                                style: TextStyle(fontSize: 14),
                              ),
                            SizedBox(height: 4),
                            Text(
                              '• Qualité: ${_selectedQualite == 'excellente' ? 'Excellente' : _selectedQualite == 'bonne' ? 'Bonne' : _selectedQualite == 'moyenne' ? 'Moyenne' : 'Mauvaise'}',
                              style: TextStyle(fontSize: 14),
                            ),
                            SizedBox(height: 4),
                            if (_hasPrixVente && _prixVenteController.text.isNotEmpty)
                              Text(
                                '• Prix: ${_prixVenteController.text} FCFA',
                                style: TextStyle(fontSize: 14),
                              ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 24),

                    // Bouton de soumission
                    ElevatedButton(
                      onPressed: _submitForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.brown[800],
                        padding: EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        widget.recolte == null ? 'Enregistrer la récolte' : 'Mettre à jour',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                    SizedBox(height: 8),

                    // Bouton annuler
                    if (widget.recolte == null)
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text('Annuler', style: TextStyle(color: Colors.grey)),
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}