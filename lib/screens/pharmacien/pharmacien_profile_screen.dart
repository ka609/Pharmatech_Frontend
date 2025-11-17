import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/pharmacie_provider.dart';

class PharmacienProfileScreen extends StatefulWidget {
  @override
  _PharmacienProfileScreenState createState() =>
      _PharmacienProfileScreenState();
}

class _PharmacienProfileScreenState extends State<PharmacienProfileScreen> {
  @override
  void initState() {
    super.initState();
    Provider.of<PharmacieProvider>(context, listen: false).loadPharmacie();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<PharmacieProvider>(context);
    final pharmacie = provider.pharmacie;

    return Scaffold(
      appBar: AppBar(title: Text("Profil Pharmacien")),
      body: provider.isLoading
          ? Center(child: CircularProgressIndicator())
          : pharmacie == null
              ? Center(child: Text("Aucune donnée"))
              : Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Nom pharmacie : ${pharmacie.nomPharmacie}",
                          style: TextStyle(fontSize: 20)),
                      SizedBox(height: 10),
                      Text("Adresse : ${pharmacie.adresse}"),
                      SizedBox(height: 10),
                      Text("Téléphone : ${pharmacie.telephone}"),
                      SizedBox(height: 10),
                      Text("Heures d'ouverture : ${pharmacie.dateOuverture}"),
                    ],
                  ),
                ),
    );
  }
}
