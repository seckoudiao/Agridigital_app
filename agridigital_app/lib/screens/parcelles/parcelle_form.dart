/**
 * ÉCRAN FORMULAIRE PARCELLE (CREATE/UPDATE)
 */

import 'package:flutter/material.dart';
import 'package:agridigital_app/models/parcelle.dart';
import 'package:agridigital_app/services/api_service.dart';

class ParcelleFormScreen extends StatefulWidget {
  final Parcelle? parcelle;
  final Function onSave;

  ParcelleFormScreen({Key? key, this.parcelle, required this.onSave})
    : super(key: key);

  @override
  _ParcelleFormScreenState createState() => _ParcelleFormScreenState();
}

class _ParcelleFormScreenState extends State<ParcelleFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService apiService = ApiService();

  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _superficieController = TextEditingController();
  final TextEditingController _localisationController = TextEditingController();
  String _selectedTypeSol = 'argileux';

  @override
  void initState() {
    super.initState();
    if (widget.parcelle != null) {
      _nomController.text = widget.parcelle!.nom;
      _superficieController.text = widget.parcelle!.superficie.toString();
      _localisationController.text = widget.parcelle!.localisation;
      _selectedTypeSol = widget.parcelle!.typeSol;
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      try {
        final parcelle = Parcelle(
          id: widget.parcelle?.id,
          nom: _nomController.text,
          superficie: double.parse(_superficieController.text),
          localisation: _localisationController.text,
          typeSol: _selectedTypeSol,
          dateCreation: widget.parcelle?.dateCreation ?? DateTime.now(),
          dateMiseAJour: DateTime.now(),
        );

        if (widget.parcelle == null) {
          await apiService.createParcelle(parcelle);
        } else {
          await apiService.updateParcelle(parcelle);
        }

        widget.onSave();
        Navigator.pop(context);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.parcelle == null
                  ? 'Parcelle créée avec succès'
                  : 'Parcelle mise à jour avec succès',
            ),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.parcelle == null ? 'Nouvelle Parcelle' : 'Modifier Parcelle',
        ),
        backgroundColor: Colors.green[800],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Nom de la parcelle
              TextFormField(
                controller: _nomController,
                decoration: InputDecoration(
                  labelText: 'Nom de la parcelle',
                  prefixIcon: Icon(Icons.agriculture),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer un nom';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),

              // Superficie
              TextFormField(
                controller: _superficieController,
                decoration: InputDecoration(
                  labelText: 'Superficie (hectares)',
                  prefixIcon: Icon(Icons.square_foot),
                  border: OutlineInputBorder(),
                  suffixText: 'ha',
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer la superficie';
                  }
                  final val = double.tryParse(value);
                  if (val == null || val <= 0) {
                    return 'Superficie invalide';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),

              // Localisation
              TextFormField(
                controller: _localisationController,
                decoration: InputDecoration(
                  labelText: 'Localisation',
                  prefixIcon: Icon(Icons.location_on),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer la localisation';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),

              // Type de sol
              DropdownButtonFormField<String>(
                initialValue: _selectedTypeSol,
                decoration: InputDecoration(
                  labelText: 'Type de sol',
                  prefixIcon: Icon(Icons.terrain),
                  border: OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem(value: 'argileux', child: Text('Argileux')),
                  DropdownMenuItem(value: 'sableux', child: Text('Sableux')),
                  DropdownMenuItem(value: 'limoneux', child: Text('Limoneux')),
                  DropdownMenuItem(value: 'tourbeux', child: Text('Tourbeux')),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedTypeSol = value!;
                  });
                },
              ),
              SizedBox(height: 24),

              // Bouton de soumission
              ElevatedButton(
                onPressed: _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[800],
                  padding: EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  widget.parcelle == null
                      ? 'Créer la parcelle'
                      : 'Mettre à jour',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
