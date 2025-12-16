/**
 * Placeholder détail d'une parcelle
 */
import 'package:flutter/material.dart';

class ParcelleDetailScreen extends StatelessWidget {
  final int parcelleId;

  const ParcelleDetailScreen({Key? key, required this.parcelleId})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Détail parcelle #$parcelleId')),
      body: Center(
        child: Text('Détails pour la parcelle $parcelleId (à implémenter)'),
      ),
    );
  }
}
