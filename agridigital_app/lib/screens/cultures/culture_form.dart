import 'package:flutter/material.dart';
import 'package:agridigital_app/models/culture.dart';
import 'package:agridigital_app/models/parcelle.dart';
import 'package:agridigital_app/services/api_service.dart';

class CultureFormScreen extends StatefulWidget {
  final Culture? culture;
  final int? parcelleId; // Si on vient d'une parcelle spécifique
  final Function onSave;

  const CultureFormScreen({
    Key? key,
    this.culture,
    this.parcelleId,
    required this.onSave,
  }) : super(key: key);

  @override
  _CultureFormScreenState createState() => _CultureFormScreenState();
}

class _CultureFormScreenState extends State<CultureFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService apiService = ApiService();

  // Contrôleurs
  final TextEditingController _nomPlanteController = TextEditingController();
  final TextEditingController _varieteController = TextEditingController();

  // Données
  List<Parcelle> parcelles = [];
  DateTime _datePlantation = DateTime.now();
  DateTime _dateRecoltePrevue = DateTime.now().add(Duration(days: 90));
  String _selectedEtat = 'semis';
  String _selectedBesoinEau = 'moyen';
  int? _selectedParcelleId;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _selectedParcelleId = widget.parcelleId;
    _loadParcelles();
  }

  Future<void> _loadParcelles() async {
    try {
      final data = await apiService.getParcelles();
      if (!mounted) return;
      setState(() {
        parcelles = data;
        _isLoading = false;
      });

      // Initialiser les valeurs si on modifie une culture existante
      if (widget.culture != null) {
        _nomPlanteController.text = widget.culture!.nomPlante;
        _varieteController.text = widget.culture!.variete;
        _datePlantation = widget.culture!.datePlantation;
        _dateRecoltePrevue = widget.culture!.dateRecoltePrevue;
        _selectedEtat = widget.culture!.etat;
        _selectedBesoinEau = widget.culture!.besoinEau;
        _selectedParcelleId = widget.culture!.parcelleId;
      } else if (_selectedParcelleId == null && parcelles.isNotEmpty) {
        // Par défaut, première parcelle
        _selectedParcelleId = parcelles.first.id;
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      _showError('Erreur de chargement des parcelles: $e');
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
    if (_selectedParcelleId == null) {
      _showError('Veuillez sélectionner une parcelle');
      return;
    }

    try {
      final culture = Culture(
        id: widget.culture?.id,
        parcelleId: _selectedParcelleId!,
        nomPlante: _nomPlanteController.text.trim(),
        variete: _varieteController.text.trim(),
        datePlantation: _datePlantation,
        dateRecoltePrevue: _dateRecoltePrevue,
        etat: _selectedEtat,
        besoinEau: _selectedBesoinEau,
      );

      if (widget.culture == null) {
        await apiService.createCulture(culture);
      } else {
        await apiService.updateCulture(culture);
      }

      if (!mounted) return;
      widget.onSave();
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.culture == null
                ? 'Culture créée avec succès'
                : 'Culture mise à jour avec succès',
          ),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      _showError('Erreur: $e');
    }
  }

  Future<void> _selectDate(BuildContext context, bool isPlantation) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isPlantation ? _datePlantation : _dateRecoltePrevue,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      locale: Locale('fr', 'FR'),
    );

    if (picked != null) {
      if (!mounted) return;
      setState(() {
        if (isPlantation) {
          _datePlantation = picked;
          // Si la date de récolte devient antérieure à la plantation + 30 jours, on l'ajuste
          if (_dateRecoltePrevue.isBefore(picked.add(Duration(days: 30)))) {
            _dateRecoltePrevue = picked.add(Duration(days: 90));
          }
        } else {
          // Vérifier que la date de récolte est après la plantation
          if (picked.isAfter(_datePlantation)) {
            _dateRecoltePrevue = picked;
          } else {
            _showError('La date de récolte doit être après la plantation');
          }
        }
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
        title: Text(
          widget.culture == null ? 'Nouvelle Culture' : 'Modifier Culture',
        ),
        backgroundColor: Colors.lightGreen[800],
        actions: [
          if (!_isLoading && widget.culture != null)
            IconButton(
              icon: Icon(Icons.delete),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text('Supprimer la culture'),
                    content: Text(
                      'Êtes-vous sûr de vouloir supprimer "${_nomPlanteController.text}" ?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text('Annuler'),
                      ),
                      TextButton(
                        onPressed: () async {
                          try {
                            await apiService.deleteCulture(widget.culture!.id!);
                            if (!mounted) return;
                            Navigator.pop(context); // Fermer la dialog
                            Navigator.pop(context); // Fermer l'écran formulaire
                            widget.onSave();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Culture supprimée avec succès'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          } catch (e) {
                            if (!mounted) return;
                            _showError('Erreur de suppression: $e');
                          }
                        },
                        child: Text(
                          'Supprimer',
                          style: TextStyle(color: Colors.red),
                        ),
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
                    // Sélection de la parcelle (si on n'est pas déjà dans une parcelle)
                    if (widget.parcelleId == null) ...[
                      DropdownButtonFormField<int>(
                        value: _selectedParcelleId,
                        decoration: InputDecoration(
                          labelText: 'Parcelle*',
                          prefixIcon: Icon(Icons.agriculture),
                          border: OutlineInputBorder(),
                          hintText: 'Sélectionnez une parcelle',
                        ),
                        items: parcelles.map((parcelle) {
                          return DropdownMenuItem<int>(
                            value: parcelle.id,
                            child: Text(
                              '${parcelle.nom} (${parcelle.superficieFormatted})',
                            ),
                          );
                        }).toList(),
                        validator: (value) {
                          if (value == null)
                            return 'Veuillez sélectionner une parcelle';
                          return null;
                        },
                        onChanged: (value) {
                          setState(() {
                            _selectedParcelleId = value;
                          });
                        },
                        isExpanded: true,
                      ),
                      SizedBox(height: 16),
                    ] else ...[
                      // Afficher la parcelle sélectionnée (non modifiable)
                      TextFormField(
                        enabled: false,
                        initialValue: parcelles
                            .firstWhere(
                              (p) => p.id == widget.parcelleId,
                              orElse: () => Parcelle(
                                id: widget.parcelleId!,
                                nom: 'Parcelle ${widget.parcelleId}',
                                superficie: 0,
                                localisation: '',
                                typeSol: 'argileux',
                                dateCreation: DateTime.now(),
                                dateMiseAJour: DateTime.now(),
                              ),
                            )
                            .nom,
                        decoration: InputDecoration(
                          labelText: 'Parcelle',
                          prefixIcon: Icon(Icons.agriculture),
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.grey[100],
                        ),
                      ),
                      SizedBox(height: 16),
                    ],

                    // Nom de la plante
                    TextFormField(
                      controller: _nomPlanteController,
                      decoration: InputDecoration(
                        labelText: 'Nom de la plante*',
                        prefixIcon: Icon(Icons.spa),
                        border: OutlineInputBorder(),
                        hintText: 'Ex: Tomate, Maïs, Blé...',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Le nom de la plante est requis';
                        }
                        if (value.trim().length < 2) {
                          return 'Le nom doit contenir au moins 2 caractères';
                        }
                        return null;
                      },
                      textCapitalization: TextCapitalization.sentences,
                    ),
                    SizedBox(height: 16),

                    // Variété
                    TextFormField(
                      controller: _varieteController,
                      decoration: InputDecoration(
                        labelText: 'Variété (optionnel)',
                        prefixIcon: Icon(Icons.agriculture_outlined),
                        border: OutlineInputBorder(),
                        hintText: 'Ex: Cœur de bœuf, Golden...',
                      ),
                      textCapitalization: TextCapitalization.sentences,
                    ),
                    SizedBox(height: 16),

                    // Dates
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => _selectDate(context, true),
                            child: InputDecorator(
                              decoration: InputDecoration(
                                labelText: 'Date de plantation*',
                                prefixIcon: Icon(Icons.calendar_today),
                                border: OutlineInputBorder(),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(_formatDate(_datePlantation)),
                                  Icon(
                                    Icons.calendar_month,
                                    color: Colors.grey,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: InkWell(
                            onTap: () => _selectDate(context, false),
                            child: InputDecorator(
                              decoration: InputDecoration(
                                labelText: 'Récolte prévue*',
                                prefixIcon: Icon(Icons.date_range),
                                border: OutlineInputBorder(),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(_formatDate(_dateRecoltePrevue)),
                                  Icon(
                                    Icons.calendar_month,
                                    color: Colors.grey,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),

                    // État
                    DropdownButtonFormField<String>(
                      value: _selectedEtat,
                      decoration: InputDecoration(
                        labelText: 'État actuel*',
                        prefixIcon: Icon(Icons.thermostat),
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'semis',
                          child: Row(
                            children: [
                              Icon(Icons.grass, color: Colors.blue),
                              SizedBox(width: 8),
                              Text('Semis'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'levée',
                          child: Row(
                            children: [
                              Icon(Icons.emergency, color: Colors.green),
                              SizedBox(width: 8),
                              Text('Levée'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'croissance',
                          child: Row(
                            children: [
                              Icon(Icons.trending_up, color: Colors.lightGreen),
                              SizedBox(width: 8),
                              Text('Croissance'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'floraison',
                          child: Row(
                            children: [
                              Icon(Icons.local_florist, color: Colors.purple),
                              SizedBox(width: 8),
                              Text('Floraison'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'maturation',
                          child: Row(
                            children: [
                              Icon(Icons.whatshot, color: Colors.orange),
                              SizedBox(width: 8),
                              Text('Maturation'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'recolte',
                          child: Row(
                            children: [
                              Icon(Icons.eco, color: Colors.red),
                              SizedBox(width: 8),
                              Text('Prête à récolter'),
                            ],
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedEtat = value;
                          });
                        }
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez sélectionner un état';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),

                    // Besoin en eau
                    DropdownButtonFormField<String>(
                      value: _selectedBesoinEau,
                      decoration: InputDecoration(
                        labelText: 'Besoin en eau*',
                        prefixIcon: Icon(Icons.water_drop),
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'faible',
                          child: Row(
                            children: [
                              Icon(
                                Icons.water_drop_outlined,
                                color: Colors.blue[100],
                              ),
                              SizedBox(width: 8),
                              Text('Faible'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'moyen',
                          child: Row(
                            children: [
                              Icon(Icons.water_drop, color: Colors.blue[300]),
                              SizedBox(width: 8),
                              Text('Moyen'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'eleve',
                          child: Row(
                            children: [
                              Icon(Icons.water, color: Colors.blue[700]),
                              SizedBox(width: 8),
                              Text('Élevé'),
                            ],
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedBesoinEau = value;
                          });
                        }
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez sélectionner le besoin en eau';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 24),

                    // Informations supplémentaires
                    Card(
                      color: Colors.lightGreen[50],
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Informations',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.lightGreen[800],
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              '• Durée estimée: ${_dateRecoltePrevue.difference(_datePlantation).inDays} jours',
                              style: TextStyle(fontSize: 14),
                            ),
                            SizedBox(height: 4),
                            Text(
                              '• État sélectionné: ${_selectedEtat == 'semis'
                                  ? 'Semis'
                                  : _selectedEtat == 'levée'
                                  ? 'Levée'
                                  : _selectedEtat == 'croissance'
                                  ? 'Croissance'
                                  : _selectedEtat == 'floraison'
                                  ? 'Floraison'
                                  : _selectedEtat == 'maturation'
                                  ? 'Maturation'
                                  : 'Prête à récolter'}',
                              style: TextStyle(fontSize: 14),
                            ),
                            SizedBox(height: 4),
                            Text(
                              '• Besoin en eau: ${_selectedBesoinEau == 'faible'
                                  ? 'Faible'
                                  : _selectedBesoinEau == 'moyen'
                                  ? 'Moyen'
                                  : 'Élevé'}',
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
                        backgroundColor: Colors.lightGreen[800],
                        padding: EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        widget.culture == null
                            ? 'Créer la culture'
                            : 'Mettre à jour',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(height: 8),

                    // Bouton annuler
                    if (widget.culture == null)
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          'Annuler',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}
