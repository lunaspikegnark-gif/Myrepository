import 'package:flutter/material.dart';
import 'etudiant.dart';

class FormulaireEtudiant extends StatefulWidget {
  final Etudiant? etudiantExist;

  const FormulaireEtudiant({super.key, this.etudiantExist});

  @override
  State<FormulaireEtudiant> createState() => _FormulaireEtudiantState();
}

class _FormulaireEtudiantState extends State<FormulaireEtudiant> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _matriculeCtrl;
  late TextEditingController _nomCtrl;
  late TextEditingController _prenomCtrl;
  late TextEditingController _telephoneCtrl;
  late TextEditingController _moyenneCtrl;

  String _filiere = 'Informatique, Réseaux et Télécoms (IRT)';
  String _niveau = 'Licence 1';

  final List<String> _filieres = [
    'Informatique, Réseaux et Télécoms (IRT)',
    'Génie Logiciel & Développement Web',
    'Finance, Comptabilité et Audit',
    'Marketing & Management',
    'Gestion des Ressources Humaines',
  ];

  final List<String> _niveaux = [
    'Licence 1',
    'Licence 2',
    'Licence 3',
    'Master 1',
    'Master 2',
  ];

  @override
  void initState() {
    super.initState();
    final e = widget.etudiantExist;
    _matriculeCtrl = TextEditingController(text: e?.matricule ?? '');
    _nomCtrl = TextEditingController(text: e?.nom ?? '');
    _prenomCtrl = TextEditingController(text: e?.prenom ?? '');
    _telephoneCtrl = TextEditingController(text: e?.telephone ?? '');
    _moyenneCtrl = TextEditingController(
      text: e != null ? e.moyenne.toString() : '',
    );

    if (e != null) {
      if (_filieres.contains(e.filiere)) _filiere = e.filiere;
      if (_niveaux.contains(e.niveau)) _niveau = e.niveau;
    }
  }

  @override
  void dispose() {
    _matriculeCtrl.dispose();
    _nomCtrl.dispose();
    _prenomCtrl.dispose();
    _telephoneCtrl.dispose();
    _moyenneCtrl.dispose();
    super.dispose();
  }

  void _validerFormulaire() {
    if (!_formKey.currentState!.validate()) return;

    final moyenne = double.parse(_moyenneCtrl.text.replaceAll(',', '.'));

    final etudiant = Etudiant(
      id: widget.etudiantExist?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      matricule: _matriculeCtrl.text.trim().toUpperCase(),
      nom: _nomCtrl.text.trim().toUpperCase(),
      prenom: _prenomCtrl.text.trim(),
      filiere: _filiere,
      niveau: _niveau,
      telephone: _telephoneCtrl.text.trim(),
      moyenne: moyenne,
    );

    Navigator.pop(context, etudiant);
  }

  @override
  Widget build(BuildContext context) {
    final estModification = widget.etudiantExist != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          estModification ? 'Modifier l\'étudiant' : 'Nouvel étudiant ITMA',
        ),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _matriculeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Matricule ITMA',
                  hintText: 'Ex: ITMA-2026-001',
                  prefixIcon: Icon(Icons.badge),
                  border: OutlineInputBorder(),
                ),
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'Veuillez saisir le matricule'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _nomCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nom',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'Veuillez saisir le nom'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _prenomCtrl,
                decoration: const InputDecoration(
                  labelText: 'Prénom(s)',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'Veuillez saisir le prénom'
                    : null,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _filiere,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Filière',
                  prefixIcon: Icon(Icons.school),
                  border: OutlineInputBorder(),
                ),
                items: _filieres
                    .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _filiere = val);
                },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _niveau,
                decoration: const InputDecoration(
                  labelText: 'Niveau',
                  prefixIcon: Icon(Icons.layers),
                  border: OutlineInputBorder(),
                ),
                items: _niveaux
                    .map((n) => DropdownMenuItem(value: n, child: Text(n)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _niveau = val);
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _telephoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Téléphone',
                  hintText: 'Ex: +223 70 00 00 00',
                  prefixIcon: Icon(Icons.phone),
                  border: OutlineInputBorder(),
                ),
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'Veuillez saisir le numéro de téléphone'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _moyenneCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Moyenne générale (/20)',
                  hintText: 'Ex: 14.5',
                  prefixIcon: Icon(Icons.grade),
                  border: OutlineInputBorder(),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Veuillez saisir la moyenne';
                  }
                  final note = double.tryParse(val.replaceAll(',', '.'));
                  if (note == null || note < 0 || note > 20) {
                    return 'La moyenne doit être comprise entre 0 et 20';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _validerFormulaire,
                icon: const Icon(Icons.save),
                label: Text(
                  estModification
                      ? 'Enregistrer les modifications'
                      : 'Ajouter l\'étudiant',
                  style: const TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D47A1),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}