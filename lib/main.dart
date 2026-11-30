import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'etudiant.dart';
import 'formulaire_etudiant.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ItmaGestionApp());
}

class ItmaGestionApp extends StatelessWidget {
  const ItmaGestionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ITMA - Gestion des Étudiants',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0D47A1),
          primary: const Color(0xFF0D47A1),
        ),
        useMaterial3: true,
      ),
      home: const ListeEtudiantsPage(),
    );
  }
}

class ListeEtudiantsPage extends StatefulWidget {
  const ListeEtudiantsPage({super.key});

  @override
  State<ListeEtudiantsPage> createState() => _ListeEtudiantsPageState();
}

class _ListeEtudiantsPageState extends State<ListeEtudiantsPage> {
  static const String _cleStockage = 'itma_etudiants_v1';

  List<Etudiant> _etudiants = [];
  String _recherche = '';
  String _filtreFiliere = 'Toutes';
  bool _chargement = true;

  final List<String> _optionsFiltre = [
    'Toutes',
    'Informatique, Réseaux et Télécoms (IRT)',
    'Génie Logiciel & Développement Web',
    'Finance, Comptabilité et Audit',
    'Marketing & Management',
    'Gestion des Ressources Humaines',
  ];

  @override
  void initState() {
    super.initState();
    _chargerEtudiants();
  }

  Future<void> _chargerEtudiants() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_cleStockage);

    if (rawList != null) {
      final decoded = rawList
          .map((item) => Etudiant.fromJson(jsonDecode(item) as Map<String, dynamic>))
          .toList();
      setState(() {
        _etudiants = decoded;
        _chargement = false;
      });
    } else {
      final exemples = [
        Etudiant(
          id: '1',
          matricule: 'ITMA-2026-001',
          nom: 'DEMBELE',
          prenom: 'Zeinabou',
          filiere: 'Informatique, Réseaux et Télécoms (IRT)',
          niveau: 'Licence 2',
          telephone: '+223 76 11 22 33',
          moyenne: 15.4,
        ),
        Etudiant(
          id: '2',
          matricule: 'ITMA-2026-002',
          nom: 'COULIBALY',
          prenom: 'Moussa',
          filiere: 'Génie Logiciel & Développement Web',
          niveau: 'Licence 2',
          telephone: '+223 66 44 55 66',
          moyenne: 13.8,
        ),
        Etudiant(
          id: '3',
          matricule: 'ITMA-2026-003',
          nom: 'TRAORE',
          prenom: 'Aminata',
          filiere: 'Finance, Comptabilité et Audit',
          niveau: 'Licence 1',
          telephone: '+223 70 88 99 00',
          moyenne: 12.2,
        ),
      ];
      setState(() {
        _etudiants = exemples;
        _chargement = false;
      });
      await _sauvegarderEtudiants();
    }
  }

  Future<void> _sauvegarderEtudiants() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = _etudiants.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList(_cleStockage, encoded);
  }

  Future<void> _ajouterEtudiant() async {
    final nouveau = await Navigator.push<Etudiant>(
      context,
      MaterialPageRoute(builder: (_) => const FormulaireEtudiant()),
    );
    if (nouveau != null) {
      setState(() => _etudiants.insert(0, nouveau));
      await _sauvegarderEtudiants();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${nouveau.prenom} ${nouveau.nom} ajouté.')),
        );
      }
    }
  }

  Future<void> _modifierEtudiant(Etudiant etudiant) async {
    final index = _etudiants.indexWhere((e) => e.id == etudiant.id);
    if (index == -1) return;

    final modifie = await Navigator.push<Etudiant>(
      context,
      MaterialPageRoute(
        builder: (_) => FormulaireEtudiant(etudiantExist: etudiant),
      ),
    );
    if (modifie != null) {
      setState(() => _etudiants[index] = modifie);
      await _sauvegarderEtudiants();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Fiche de ${modifie.nom} mise à jour.')),
        );
      }
    }
  }

  Future<void> _supprimerEtudiant(Etudiant etudiant) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text(
          'Supprimer ${etudiant.prenom} ${etudiant.nom} (${etudiant.matricule}) ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirme == true) {
      setState(() => _etudiants.removeWhere((e) => e.id == etudiant.id));
      await _sauvegarderEtudiants();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Étudiant supprimé.')),
        );
      }
    }
  }

  List<Etudiant> get _etudiantsFiltres {
    return _etudiants.where((e) {
      final matchFiliere =
          _filtreFiliere == 'Toutes' || e.filiere == _filtreFiliere;
      final q = _recherche.trim().toLowerCase();
      final matchRecherche = q.isEmpty ||
          e.nom.toLowerCase().contains(q) ||
          e.prenom.toLowerCase().contains(q) ||
          e.matricule.toLowerCase().contains(q);
      return matchFiliere && matchRecherche;
    }).toList();
  }

  double get _moyenneGenerale {
    if (_etudiants.isEmpty) return 0;
    final somme = _etudiants.fold<double>(0, (acc, e) => acc + e.moyenne);
    return somme / _etudiants.length;
  }

  @override
  Widget build(BuildContext context) {
    final liste = _etudiantsFiltres;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ITMA — Gestion Étudiants',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              'Institut Privé Africain de Technologies et de Management',
              style: TextStyle(fontSize: 11),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
      ),
      body: _chargement
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  color: const Color(0xFFE3F2FD),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatBadge(
                        label: 'Étudiants',
                        valeur: '${_etudiants.length}',
                      ),
                      _StatBadge(
                        label: 'Affichés',
                        valeur: '${liste.length}',
                      ),
                      _StatBadge(
                        label: 'Moyenne /20',
                        valeur: _moyenneGenerale.toStringAsFixed(2),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
                  child: TextField(
                    onChanged: (val) => setState(() => _recherche = val),
                    decoration: InputDecoration(
                      hintText: 'Rechercher par nom, prénom ou matricule...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      isDense: true,
                    ),
                  ),
                ),
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    scrollDirection: Axis.horizontal,
                    itemCount: _optionsFiltre.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, idx) {
                      final option = _optionsFiltre[idx];
                      final selectionne = _filtreFiliere == option;
                      return ChoiceChip(
                        label: Text(
                          option,
                          style: const TextStyle(fontSize: 12),
                        ),
                        selected: selectionne,
                        onSelected: (_) =>
                            setState(() => _filtreFiliere = option),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: liste.isEmpty
                      ? const Center(
                          child: Text('Aucun étudiant trouvé.'),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: liste.length,
                          itemBuilder: (context, index) {
                            final e = liste[index];
                            final estAdmis = e.moyenne >= 10;

                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              elevation: 2,
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                leading: CircleAvatar(
                                  backgroundColor: estAdmis
                                      ? const Color(0xFF0D47A1)
                                      : Colors.orange.shade800,
                                  foregroundColor: Colors.white,
                                  child: Text(
                                    e.nom.isNotEmpty ? e.nom[0] : '?',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  '${e.nom} ${e.prenom}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text('${e.matricule} • ${e.niveau}'),
                                    Text(
                                      e.filiere,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Tél : ${e.telephone}  |  Moyenne : ${e.moyenne.toStringAsFixed(2)}/20',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: estAdmis
                                            ? Colors.green.shade800
                                            : Colors.red.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                                trailing: PopupMenuButton<String>(
                                  onSelected: (action) {
                                    if (action == 'edit') {
                                      _modifierEtudiant(e);
                                    } else if (action == 'delete') {
                                      _supprimerEtudiant(e);
                                    }
                                  },
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Row(
                                        children: [
                                          Icon(Icons.edit, size: 18),
                                          SizedBox(width: 8),
                                          Text('Modifier'),
                                        ],
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.delete,
                                            size: 18,
                                            color: Colors.red,
                                          ),
                                          SizedBox(width: 8),
                                          Text(
                                            'Supprimer',
                                            style: TextStyle(color: Colors.red),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _ajouterEtudiant,
        icon: const Icon(Icons.person_add),
        label: const Text('Ajouter'),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  final String label;
  final String valeur;

  const _StatBadge({required this.label, required this.valeur});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          valeur,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0D47A1),
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Colors.black87),
        ),
      ],
    );
  }
}import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'etudiant.dart';
import 'formulaire_etudiant.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ItmaGestionApp());
}

class ItmaGestionApp extends StatelessWidget {
  const ItmaGestionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ITMA - Gestion des Étudiants',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0D47A1),
          primary: const Color(0xFF0D47A1),
        ),
        useMaterial3: true,
      ),
      home: const ListeEtudiantsPage(),
    );
  }
}

class ListeEtudiantsPage extends StatefulWidget {
  const ListeEtudiantsPage({super.key});

  @override
  State<ListeEtudiantsPage> createState() => _ListeEtudiantsPageState();
}

class _ListeEtudiantsPageState extends State<ListeEtudiantsPage> {
  static const String _cleStockage = 'itma_etudiants_v1';

  List<Etudiant> _etudiants = [];
  String _recherche = '';
  String _filtreFiliere = 'Toutes';
  bool _chargement = true;

  final List<String> _optionsFiltre = [
    'Toutes',
    'Informatique, Réseaux et Télécoms (IRT)',
    'Génie Logiciel & Développement Web',
    'Finance, Comptabilité et Audit',
    'Marketing & Management',
    'Gestion des Ressources Humaines',
  ];

  @override
  void initState() {
    super.initState();
    _chargerEtudiants();
  }

  Future<void> _chargerEtudiants() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_cleStockage);

    if (rawList != null) {
      final decoded = rawList
          .map((item) => Etudiant.fromJson(jsonDecode(item) as Map<String, dynamic>))
          .toList();
      setState(() {
        _etudiants = decoded;
        _chargement = false;
      });
    } else {
      final exemples = [
        Etudiant(
          id: '1',
          matricule: 'ITMA-2026-001',
          nom: 'DEMBELE',
          prenom: 'Zeinabou',
          filiere: 'Informatique, Réseaux et Télécoms (IRT)',
          niveau: 'Licence 2',
          telephone: '+223 76 11 22 33',
          moyenne: 15.4,
        ),
        Etudiant(
          id: '2',
          matricule: 'ITMA-2026-002',
          nom: 'COULIBALY',
          prenom: 'Moussa',
          filiere: 'Génie Logiciel & Développement Web',
          niveau: 'Licence 2',
          telephone: '+223 66 44 55 66',
          moyenne: 13.8,
        ),
        Etudiant(
          id: '3',
          matricule: 'ITMA-2026-003',
          nom: 'TRAORE',
          prenom: 'Aminata',
          filiere: 'Finance, Comptabilité et Audit',
          niveau: 'Licence 1',
          telephone: '+223 70 88 99 00',
          moyenne: 12.2,
        ),
      ];
      setState(() {
        _etudiants = exemples;
        _chargement = false;
      });
      await _sauvegarderEtudiants();
    }
  }

  Future<void> _sauvegarderEtudiants() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = _etudiants.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList(_cleStockage, encoded);
  }

  Future<void> _ajouterEtudiant() async {
    final nouveau = await Navigator.push<Etudiant>(
      context,
      MaterialPageRoute(builder: (_) => const FormulaireEtudiant()),
    );
    if (nouveau != null) {
      setState(() => _etudiants.insert(0, nouveau));
      await _sauvegarderEtudiants();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${nouveau.prenom} ${nouveau.nom} ajouté.')),
        );
      }
    }
  }

  Future<void> _modifierEtudiant(Etudiant etudiant) async {
    final index = _etudiants.indexWhere((e) => e.id == etudiant.id);
    if (index == -1) return;

    final modifie = await Navigator.push<Etudiant>(
      context,
      MaterialPageRoute(
        builder: (_) => FormulaireEtudiant(etudiantExist: etudiant),
      ),
    );
    if (modifie != null) {
      setState(() => _etudiants[index] = modifie);
      await _sauvegarderEtudiants();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Fiche de ${modifie.nom} mise à jour.')),
        );
      }
    }
  }

  Future<void> _supprimerEtudiant(Etudiant etudiant) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text(
          'Supprimer ${etudiant.prenom} ${etudiant.nom} (${etudiant.matricule}) ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirme == true) {
      setState(() => _etudiants.removeWhere((e) => e.id == etudiant.id));
      await _sauvegarderEtudiants();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Étudiant supprimé.')),
        );
      }
    }
  }

  List<Etudiant> get _etudiantsFiltres {
    return _etudiants.where((e) {
      final matchFiliere =
          _filtreFiliere == 'Toutes' || e.filiere == _filtreFiliere;
      final q = _recherche.trim().toLowerCase();
      final matchRecherche = q.isEmpty ||
          e.nom.toLowerCase().contains(q) ||
          e.prenom.toLowerCase().contains(q) ||
          e.matricule.toLowerCase().contains(q);
      return matchFiliere && matchRecherche;
    }).toList();
  }

  double get _moyenneGenerale {
    if (_etudiants.isEmpty) return 0;
    final somme = _etudiants.fold<double>(0, (acc, e) => acc + e.moyenne);
    return somme / _etudiants.length;
  }

  @override
  Widget build(BuildContext context) {
    final liste = _etudiantsFiltres;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ITMA — Gestion Étudiants',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              'Institut Privé Africain de Technologies et de Management',
              style: TextStyle(fontSize: 11),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
      ),
      body: _chargement
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  color: const Color(0xFFE3F2FD),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatBadge(
                        label: 'Étudiants',
                        valeur: '${_etudiants.length}',
                      ),
                      _StatBadge(
                        label: 'Affichés',
                        valeur: '${liste.length}',
                      ),
                      _StatBadge(
                        label: 'Moyenne /20',
                        valeur: _moyenneGenerale.toStringAsFixed(2),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
                  child: TextField(
                    onChanged: (val) => setState(() => _recherche = val),
                    decoration: InputDecoration(
                      hintText: 'Rechercher par nom, prénom ou matricule...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      isDense: true,
                    ),
                  ),
                ),
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    scrollDirection: Axis.horizontal,
                    itemCount: _optionsFiltre.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, idx) {
                      final option = _optionsFiltre[idx];
                      final selectionne = _filtreFiliere == option;
                      return ChoiceChip(
                        label: Text(
                          option,
                          style: const TextStyle(fontSize: 12),
                        ),
                        selected: selectionne,
                        onSelected: (_) =>
                            setState(() => _filtreFiliere = option),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: liste.isEmpty
                      ? const Center(
                          child: Text('Aucun étudiant trouvé.'),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: liste.length,
                          itemBuilder: (context, index) {
                            final e = liste[index];
                            final estAdmis = e.moyenne >= 10;

                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              elevation: 2,
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                leading: CircleAvatar(
                                  backgroundColor: estAdmis
                                      ? const Color(0xFF0D47A1)
                                      : Colors.orange.shade800,
                                  foregroundColor: Colors.white,
                                  child: Text(
                                    e.nom.isNotEmpty ? e.nom[0] : '?',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  '${e.nom} ${e.prenom}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text('${e.matricule} • ${e.niveau}'),
                                    Text(
                                      e.filiere,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Tél : ${e.telephone}  |  Moyenne : ${e.moyenne.toStringAsFixed(2)}/20',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: estAdmis
                                            ? Colors.green.shade800
                                            : Colors.red.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                                trailing: PopupMenuButton<String>(
                                  onSelected: (action) {
                                    if (action == 'edit') {
                                      _modifierEtudiant(e);
                                    } else if (action == 'delete') {
                                      _supprimerEtudiant(e);
                                    }
                                  },
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Row(
                                        children: [
                                          Icon(Icons.edit, size: 18),
                                          SizedBox(width: 8),
                                          Text('Modifier'),
                                        ],
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.delete,
                                            size: 18,
                                            color: Colors.red,
                                          ),
                                          SizedBox(width: 8),
                                          Text(
                                            'Supprimer',
                                            style: TextStyle(color: Colors.red),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _ajouterEtudiant,
        icon: const Icon(Icons.person_add),
        label: const Text('Ajouter'),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  final String label;
  final String valeur;

  const _StatBadge({required this.label, required this.valeur});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          valeur,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0D47A1),
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Colors.black87),
        ),
      ],
    );
  }
}import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'etudiant.dart';
import 'formulaire_etudiant.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ItmaGestionApp());
}

class ItmaGestionApp extends StatelessWidget {
  const ItmaGestionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ITMA - Gestion des Étudiants',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0D47A1),
          primary: const Color(0xFF0D47A1),
        ),
        useMaterial3: true,
      ),
      home: const ListeEtudiantsPage(),
    );
  }
}

class ListeEtudiantsPage extends StatefulWidget {
  const ListeEtudiantsPage({super.key});

  @override
  State<ListeEtudiantsPage> createState() => _ListeEtudiantsPageState();
}

class _ListeEtudiantsPageState extends State<ListeEtudiantsPage> {
  static const String _cleStockage = 'itma_etudiants_v1';

  List<Etudiant> _etudiants = [];
  String _recherche = '';
  String _filtreFiliere = 'Toutes';
  bool _chargement = true;

  final List<String> _optionsFiltre = [
    'Toutes',
    'Informatique, Réseaux et Télécoms (IRT)',
    'Génie Logiciel & Développement Web',
    'Finance, Comptabilité et Audit',
    'Marketing & Management',
    'Gestion des Ressources Humaines',
  ];

  @override
  void initState() {
    super.initState();
    _chargerEtudiants();
  }

  Future<void> _chargerEtudiants() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_cleStockage);

    if (rawList != null) {
      final decoded = rawList
          .map((item) => Etudiant.fromJson(jsonDecode(item) as Map<String, dynamic>))
          .toList();
      setState(() {
        _etudiants = decoded;
        _chargement = false;
      });
    } else {
      final exemples = [
        Etudiant(
          id: '1',
          matricule: 'ITMA-2026-001',
          nom: 'DEMBELE',
          prenom: 'Zeinabou',
          filiere: 'Informatique, Réseaux et Télécoms (IRT)',
          niveau: 'Licence 2',
          telephone: '+223 76 11 22 33',
          moyenne: 15.4,
        ),
        Etudiant(
          id: '2',
          matricule: 'ITMA-2026-002',
          nom: 'COULIBALY',
          prenom: 'Moussa',
          filiere: 'Génie Logiciel & Développement Web',
          niveau: 'Licence 2',
          telephone: '+223 66 44 55 66',
          moyenne: 13.8,
        ),
        Etudiant(
          id: '3',
          matricule: 'ITMA-2026-003',
          nom: 'TRAORE',
          prenom: 'Aminata',
          filiere: 'Finance, Comptabilité et Audit',
          niveau: 'Licence 1',
          telephone: '+223 70 88 99 00',
          moyenne: 12.2,
        ),
      ];
      setState(() {
        _etudiants = exemples;
        _chargement = false;
      });
      await _sauvegarderEtudiants();
    }
  }

  Future<void> _sauvegarderEtudiants() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = _etudiants.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList(_cleStockage, encoded);
  }

  Future<void> _ajouterEtudiant() async {
    final nouveau = await Navigator.push<Etudiant>(
      context,
      MaterialPageRoute(builder: (_) => const FormulaireEtudiant()),
    );
    if (nouveau != null) {
      setState(() => _etudiants.insert(0, nouveau));
      await _sauvegarderEtudiants();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${nouveau.prenom} ${nouveau.nom} ajouté.')),
        );
      }
    }
  }

  Future<void> _modifierEtudiant(Etudiant etudiant) async {
    final index = _etudiants.indexWhere((e) => e.id == etudiant.id);
    if (index == -1) return;

    final modifie = await Navigator.push<Etudiant>(
      context,
      MaterialPageRoute(
        builder: (_) => FormulaireEtudiant(etudiantExist: etudiant),
      ),
    );
    if (modifie != null) {
      setState(() => _etudiants[index] = modifie);
      await _sauvegarderEtudiants();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Fiche de ${modifie.nom} mise à jour.')),
        );
      }
    }
  }

  Future<void> _supprimerEtudiant(Etudiant etudiant) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text(
          'Supprimer ${etudiant.prenom} ${etudiant.nom} (${etudiant.matricule}) ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirme == true) {
      setState(() => _etudiants.removeWhere((e) => e.id == etudiant.id));
      await _sauvegarderEtudiants();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Étudiant supprimé.')),
        );
      }
    }
  }

  List<Etudiant> get _etudiantsFiltres {
    return _etudiants.where((e) {
      final matchFiliere =
          _filtreFiliere == 'Toutes' || e.filiere == _filtreFiliere;
      final q = _recherche.trim().toLowerCase();
      final matchRecherche = q.isEmpty ||
          e.nom.toLowerCase().contains(q) ||
          e.prenom.toLowerCase().contains(q) ||
          e.matricule.toLowerCase().contains(q);
      return matchFiliere && matchRecherche;
    }).toList();
  }

  double get _moyenneGenerale {
    if (_etudiants.isEmpty) return 0;
    final somme = _etudiants.fold<double>(0, (acc, e) => acc + e.moyenne);
    return somme / _etudiants.length;
  }

  @override
  Widget build(BuildContext context) {
    final liste = _etudiantsFiltres;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ITMA — Gestion Étudiants',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              'Institut Privé Africain de Technologies et de Management',
              style: TextStyle(fontSize: 11),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
      ),
      body: _chargement
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  color: const Color(0xFFE3F2FD),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatBadge(
                        label: 'Étudiants',
                        valeur: '${_etudiants.length}',
                      ),
                      _StatBadge(
                        label: 'Affichés',
                        valeur: '${liste.length}',
                      ),
                      _StatBadge(
                        label: 'Moyenne /20',
                        valeur: _moyenneGenerale.toStringAsFixed(2),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
                  child: TextField(
                    onChanged: (val) => setState(() => _recherche = val),
                    decoration: InputDecoration(
                      hintText: 'Rechercher par nom, prénom ou matricule...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      isDense: true,
                    ),
                  ),
                ),
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    scrollDirection: Axis.horizontal,
                    itemCount: _optionsFiltre.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, idx) {
                      final option = _optionsFiltre[idx];
                      final selectionne = _filtreFiliere == option;
                      return ChoiceChip(
                        label: Text(
                          option,
                          style: const TextStyle(fontSize: 12),
                        ),
                        selected: selectionne,
                        onSelected: (_) =>
                            setState(() => _filtreFiliere = option),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: liste.isEmpty
                      ? const Center(
                          child: Text('Aucun étudiant trouvé.'),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: liste.length,
                          itemBuilder: (context, index) {
                            final e = liste[index];
                            final estAdmis = e.moyenne >= 10;

                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              elevation: 2,
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                leading: CircleAvatar(
                                  backgroundColor: estAdmis
                                      ? const Color(0xFF0D47A1)
                                      : Colors.orange.shade800,
                                  foregroundColor: Colors.white,
                                  child: Text(
                                    e.nom.isNotEmpty ? e.nom[0] : '?',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  '${e.nom} ${e.prenom}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text('${e.matricule} • ${e.niveau}'),
                                    Text(
                                      e.filiere,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Tél : ${e.telephone}  |  Moyenne : ${e.moyenne.toStringAsFixed(2)}/20',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: estAdmis
                                            ? Colors.green.shade800
                                            : Colors.red.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                                trailing: PopupMenuButton<String>(
                                  onSelected: (action) {
                                    if (action == 'edit') {
                                      _modifierEtudiant(e);
                                    } else if (action == 'delete') {
                                      _supprimerEtudiant(e);
                                    }
                                  },
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Row(
                                        children: [
                                          Icon(Icons.edit, size: 18),
                                          SizedBox(width: 8),
                                          Text('Modifier'),
                                        ],
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.delete,
                                            size: 18,
                                            color: Colors.red,
                                          ),
                                          SizedBox(width: 8),
                                          Text(
                                            'Supprimer',
                                            style: TextStyle(color: Colors.red),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _ajouterEtudiant,
        icon: const Icon(Icons.person_add),
        label: const Text('Ajouter'),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  final String label;
  final String valeur;

  const _StatBadge({required this.label, required this.valeur});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          valeur,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0D47A1),
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Colors.black87),
        ),
      ],
    );
  }
}import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'etudiant.dart';
import 'formulaire_etudiant.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ItmaGestionApp());
}

class ItmaGestionApp extends StatelessWidget {
  const ItmaGestionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ITMA - Gestion des Étudiants',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0D47A1),
          primary: const Color(0xFF0D47A1),
        ),
        useMaterial3: true,
      ),
      home: const ListeEtudiantsPage(),
    );
  }
}

class ListeEtudiantsPage extends StatefulWidget {
  const ListeEtudiantsPage({super.key});

  @override
  State<ListeEtudiantsPage> createState() => _ListeEtudiantsPageState();
}

class _ListeEtudiantsPageState extends State<ListeEtudiantsPage> {
  static const String _cleStockage = 'itma_etudiants_v1';

  List<Etudiant> _etudiants = [];
  String _recherche = '';
  String _filtreFiliere = 'Toutes';
  bool _chargement = true;

  final List<String> _optionsFiltre = [
    'Toutes',
    'Informatique, Réseaux et Télécoms (IRT)',
    'Génie Logiciel & Développement Web',
    'Finance, Comptabilité et Audit',
    'Marketing & Management',
    'Gestion des Ressources Humaines',
  ];

  @override
  void initState() {
    super.initState();
    _chargerEtudiants();
  }

  Future<void> _chargerEtudiants() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_cleStockage);

    if (rawList != null) {
      final decoded = rawList
          .map((item) => Etudiant.fromJson(jsonDecode(item) as Map<String, dynamic>))
          .toList();
      setState(() {
        _etudiants = decoded;
        _chargement = false;
      });
    } else {
      final exemples = [
        Etudiant(
          id: '1',
          matricule: 'ITMA-2026-001',
          nom: 'DEMBELE',
          prenom: 'Zeinabou',
          filiere: 'Informatique, Réseaux et Télécoms (IRT)',
          niveau: 'Licence 2',
          telephone: '+223 76 11 22 33',
          moyenne: 15.4,
        ),
        Etudiant(
          id: '2',
          matricule: 'ITMA-2026-002',
          nom: 'COULIBALY',
          prenom: 'Moussa',
          filiere: 'Génie Logiciel & Développement Web',
          niveau: 'Licence 2',
          telephone: '+223 66 44 55 66',
          moyenne: 13.8,
        ),
        Etudiant(
          id: '3',
          matricule: 'ITMA-2026-003',
          nom: 'TRAORE',
          prenom: 'Aminata',
          filiere: 'Finance, Comptabilité et Audit',
          niveau: 'Licence 1',
          telephone: '+223 70 88 99 00',
          moyenne: 12.2,
        ),
      ];
      setState(() {
        _etudiants = exemples;
        _chargement = false;
      });
      await _sauvegarderEtudiants();
    }
  }

  Future<void> _sauvegarderEtudiants() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = _etudiants.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList(_cleStockage, encoded);
  }

  Future<void> _ajouterEtudiant() async {
    final nouveau = await Navigator.push<Etudiant>(
      context,
      MaterialPageRoute(builder: (_) => const FormulaireEtudiant()),
    );
    if (nouveau != null) {
      setState(() => _etudiants.insert(0, nouveau));
      await _sauvegarderEtudiants();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${nouveau.prenom} ${nouveau.nom} ajouté.')),
        );
      }
    }
  }

  Future<void> _modifierEtudiant(Etudiant etudiant) async {
    final index = _etudiants.indexWhere((e) => e.id == etudiant.id);
    if (index == -1) return;

    final modifie = await Navigator.push<Etudiant>(
      context,
      MaterialPageRoute(
        builder: (_) => FormulaireEtudiant(etudiantExist: etudiant),
      ),
    );
    if (modifie != null) {
      setState(() => _etudiants[index] = modifie);
      await _sauvegarderEtudiants();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Fiche de ${modifie.nom} mise à jour.')),
        );
      }
    }
  }

  Future<void> _supprimerEtudiant(Etudiant etudiant) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text(
          'Supprimer ${etudiant.prenom} ${etudiant.nom} (${etudiant.matricule}) ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirme == true) {
      setState(() => _etudiants.removeWhere((e) => e.id == etudiant.id));
      await _sauvegarderEtudiants();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Étudiant supprimé.')),
        );
      }
    }
  }

  List<Etudiant> get _etudiantsFiltres {
    return _etudiants.where((e) {
      final matchFiliere =
          _filtreFiliere == 'Toutes' || e.filiere == _filtreFiliere;
      final q = _recherche.trim().toLowerCase();
      final matchRecherche = q.isEmpty ||
          e.nom.toLowerCase().contains(q) ||
          e.prenom.toLowerCase().contains(q) ||
          e.matricule.toLowerCase().contains(q);
      return matchFiliere && matchRecherche;
    }).toList();
  }

  double get _moyenneGenerale {
    if (_etudiants.isEmpty) return 0;
    final somme = _etudiants.fold<double>(0, (acc, e) => acc + e.moyenne);
    return somme / _etudiants.length;
  }

  @override
  Widget build(BuildContext context) {
    final liste = _etudiantsFiltres;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ITMA — Gestion Étudiants',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              'Institut Privé Africain de Technologies et de Management',
              style: TextStyle(fontSize: 11),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
      ),
      body: _chargement
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  color: const Color(0xFFE3F2FD),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatBadge(
                        label: 'Étudiants',
                        valeur: '${_etudiants.length}',
                      ),
                      _StatBadge(
                        label: 'Affichés',
                        valeur: '${liste.length}',
                      ),
                      _StatBadge(
                        label: 'Moyenne /20',
                        valeur: _moyenneGenerale.toStringAsFixed(2),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
                  child: TextField(
                    onChanged: (val) => setState(() => _recherche = val),
                    decoration: InputDecoration(
                      hintText: 'Rechercher par nom, prénom ou matricule...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      isDense: true,
                    ),
                  ),
                ),
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    scrollDirection: Axis.horizontal,
                    itemCount: _optionsFiltre.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, idx) {
                      final option = _optionsFiltre[idx];
                      final selectionne = _filtreFiliere == option;
                      return ChoiceChip(
                        label: Text(
                          option,
                          style: const TextStyle(fontSize: 12),
                        ),
                        selected: selectionne,
                        onSelected: (_) =>
                            setState(() => _filtreFiliere = option),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: liste.isEmpty
                      ? const Center(
                          child: Text('Aucun étudiant trouvé.'),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: liste.length,
                          itemBuilder: (context, index) {
                            final e = liste[index];
                            final estAdmis = e.moyenne >= 10;

                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              elevation: 2,
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                leading: CircleAvatar(
                                  backgroundColor: estAdmis
                                      ? const Color(0xFF0D47A1)
                                      : Colors.orange.shade800,
                                  foregroundColor: Colors.white,
                                  child: Text(
                                    e.nom.isNotEmpty ? e.nom[0] : '?',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  '${e.nom} ${e.prenom}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text('${e.matricule} • ${e.niveau}'),
                                    Text(
                                      e.filiere,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Tél : ${e.telephone}  |  Moyenne : ${e.moyenne.toStringAsFixed(2)}/20',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: estAdmis
                                            ? Colors.green.shade800
                                            : Colors.red.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                                trailing: PopupMenuButton<String>(
                                  onSelected: (action) {
                                    if (action == 'edit') {
                                      _modifierEtudiant(e);
                                    } else if (action == 'delete') {
                                      _supprimerEtudiant(e);
                                    }
                                  },
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Row(
                                        children: [
                                          Icon(Icons.edit, size: 18),
                                          SizedBox(width: 8),
                                          Text('Modifier'),
                                        ],
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.delete,
                                            size: 18,
                                            color: Colors.red,
                                          ),
                                          SizedBox(width: 8),
                                          Text(
                                            'Supprimer',
                                            style: TextStyle(color: Colors.red),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _ajouterEtudiant,
        icon: const Icon(Icons.person_add),
        label: const Text('Ajouter'),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  final String label;
  final String valeur;

  const _StatBadge({required this.label, required this.valeur});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          valeur,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0D47A1),
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Colors.black87),
        ),
      ],
    );
  }
}import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'etudiant.dart';
import 'formulaire_etudiant.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ItmaGestionApp());
}

class ItmaGestionApp extends StatelessWidget {
  const ItmaGestionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ITMA - Gestion des Étudiants',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0D47A1),
          primary: const Color(0xFF0D47A1),
        ),
        useMaterial3: true,
      ),
      home: const ListeEtudiantsPage(),
    );
  }
}

class ListeEtudiantsPage extends StatefulWidget {
  const ListeEtudiantsPage({super.key});

  @override
  State<ListeEtudiantsPage> createState() => _ListeEtudiantsPageState();
}

class _ListeEtudiantsPageState extends State<ListeEtudiantsPage> {
  static const String _cleStockage = 'itma_etudiants_v1';

  List<Etudiant> _etudiants = [];
  String _recherche = '';
  String _filtreFiliere = 'Toutes';
  bool _chargement = true;

  final List<String> _optionsFiltre = [
    'Toutes',
    'Informatique, Réseaux et Télécoms (IRT)',
    'Génie Logiciel & Développement Web',
    'Finance, Comptabilité et Audit',
    'Marketing & Management',
    'Gestion des Ressources Humaines',
  ];

  @override
  void initState() {
    super.initState();
    _chargerEtudiants();
  }

  Future<void> _chargerEtudiants() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_cleStockage);

    if (rawList != null) {
      final decoded = rawList
          .map((item) => Etudiant.fromJson(jsonDecode(item) as Map<String, dynamic>))
          .toList();
      setState(() {
        _etudiants = decoded;
        _chargement = false;
      });
    } else {
      final exemples = [
        Etudiant(
          id: '1',
          matricule: 'ITMA-2026-001',
          nom: 'DEMBELE',
          prenom: 'Zeinabou',
          filiere: 'Informatique, Réseaux et Télécoms (IRT)',
          niveau: 'Licence 2',
          telephone: '+223 76 11 22 33',
          moyenne: 15.4,
        ),
        Etudiant(
          id: '2',
          matricule: 'ITMA-2026-002',
          nom: 'COULIBALY',
          prenom: 'Moussa',
          filiere: 'Génie Logiciel & Développement Web',
          niveau: 'Licence 2',
          telephone: '+223 66 44 55 66',
          moyenne: 13.8,
        ),
        Etudiant(
          id: '3',
          matricule: 'ITMA-2026-003',
          nom: 'TRAORE',
          prenom: 'Aminata',
          filiere: 'Finance, Comptabilité et Audit',
          niveau: 'Licence 1',
          telephone: '+223 70 88 99 00',
          moyenne: 12.2,
        ),
      ];
      setState(() {
        _etudiants = exemples;
        _chargement = false;
      });
      await _sauvegarderEtudiants();
    }
  }

  Future<void> _sauvegarderEtudiants() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = _etudiants.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList(_cleStockage, encoded);
  }

  Future<void> _ajouterEtudiant() async {
    final nouveau = await Navigator.push<Etudiant>(
      context,
      MaterialPageRoute(builder: (_) => const FormulaireEtudiant()),
    );
    if (nouveau != null) {
      setState(() => _etudiants.insert(0, nouveau));
      await _sauvegarderEtudiants();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${nouveau.prenom} ${nouveau.nom} ajouté.')),
        );
      }
    }
  }

  Future<void> _modifierEtudiant(Etudiant etudiant) async {
    final index = _etudiants.indexWhere((e) => e.id == etudiant.id);
    if (index == -1) return;

    final modifie = await Navigator.push<Etudiant>(
      context,
      MaterialPageRoute(
        builder: (_) => FormulaireEtudiant(etudiantExist: etudiant),
      ),
    );
    if (modifie != null) {
      setState(() => _etudiants[index] = modifie);
      await _sauvegarderEtudiants();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Fiche de ${modifie.nom} mise à jour.')),
        );
      }
    }
  }

  Future<void> _supprimerEtudiant(Etudiant etudiant) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text(
          'Supprimer ${etudiant.prenom} ${etudiant.nom} (${etudiant.matricule}) ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirme == true) {
      setState(() => _etudiants.removeWhere((e) => e.id == etudiant.id));
      await _sauvegarderEtudiants();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Étudiant supprimé.')),
        );
      }
    }
  }

  List<Etudiant> get _etudiantsFiltres {
    return _etudiants.where((e) {
      final matchFiliere =
          _filtreFiliere == 'Toutes' || e.filiere == _filtreFiliere;
      final q = _recherche.trim().toLowerCase();
      final matchRecherche = q.isEmpty ||
          e.nom.toLowerCase().contains(q) ||
          e.prenom.toLowerCase().contains(q) ||
          e.matricule.toLowerCase().contains(q);
      return matchFiliere && matchRecherche;
    }).toList();
  }

  double get _moyenneGenerale {
    if (_etudiants.isEmpty) return 0;
    final somme = _etudiants.fold<double>(0, (acc, e) => acc + e.moyenne);
    return somme / _etudiants.length;
  }

  @override
  Widget build(BuildContext context) {
    final liste = _etudiantsFiltres;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ITMA — Gestion Étudiants',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              'Institut Privé Africain de Technologies et de Management',
              style: TextStyle(fontSize: 11),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
      ),
      body: _chargement
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  color: const Color(0xFFE3F2FD),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatBadge(
                        label: 'Étudiants',
                        valeur: '${_etudiants.length}',
                      ),
                      _StatBadge(
                        label: 'Affichés',
                        valeur: '${liste.length}',
                      ),
                      _StatBadge(
                        label: 'Moyenne /20',
                        valeur: _moyenneGenerale.toStringAsFixed(2),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
                  child: TextField(
                    onChanged: (val) => setState(() => _recherche = val),
                    decoration: InputDecoration(
                      hintText: 'Rechercher par nom, prénom ou matricule...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      isDense: true,
                    ),
                  ),
                ),
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    scrollDirection: Axis.horizontal,
                    itemCount: _optionsFiltre.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, idx) {
                      final option = _optionsFiltre[idx];
                      final selectionne = _filtreFiliere == option;
                      return ChoiceChip(
                        label: Text(
                          option,
                          style: const TextStyle(fontSize: 12),
                        ),
                        selected: selectionne,
                        onSelected: (_) =>
                            setState(() => _filtreFiliere = option),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: liste.isEmpty
                      ? const Center(
                          child: Text('Aucun étudiant trouvé.'),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: liste.length,
                          itemBuilder: (context, index) {
                            final e = liste[index];
                            final estAdmis = e.moyenne >= 10;

                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              elevation: 2,
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                leading: CircleAvatar(
                                  backgroundColor: estAdmis
                                      ? const Color(0xFF0D47A1)
                                      : Colors.orange.shade800,
                                  foregroundColor: Colors.white,
                                  child: Text(
                                    e.nom.isNotEmpty ? e.nom[0] : '?',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  '${e.nom} ${e.prenom}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text('${e.matricule} • ${e.niveau}'),
                                    Text(
                                      e.filiere,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Tél : ${e.telephone}  |  Moyenne : ${e.moyenne.toStringAsFixed(2)}/20',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: estAdmis
                                            ? Colors.green.shade800
                                            : Colors.red.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                                trailing: PopupMenuButton<String>(
                                  onSelected: (action) {
                                    if (action == 'edit') {
                                      _modifierEtudiant(e);
                                    } else if (action == 'delete') {
                                      _supprimerEtudiant(e);
                                    }
                                  },
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Row(
                                        children: [
                                          Icon(Icons.edit, size: 18),
                                          SizedBox(width: 8),
                                          Text('Modifier'),
                                        ],
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.delete,
                                            size: 18,
                                            color: Colors.red,
                                          ),
                                          SizedBox(width: 8),
                                          Text(
                                            'Supprimer',
                                            style: TextStyle(color: Colors.red),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _ajouterEtudiant,
        icon: const Icon(Icons.person_add),
        label: const Text('Ajouter'),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  final String label;
  final String valeur;

  const _StatBadge({required this.label, required this.valeur});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          valeur,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0D47A1),
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Colors.black87),
        ),
      ],
    );
  }
}import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'etudiant.dart';
import 'formulaire_etudiant.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ItmaGestionApp());
}

class ItmaGestionApp extends StatelessWidget {
  const ItmaGestionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ITMA - Gestion des Étudiants',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0D47A1),
          primary: const Color(0xFF0D47A1),
        ),
        useMaterial3: true,
      ),
      home: const ListeEtudiantsPage(),
    );
  }
}

class ListeEtudiantsPage extends StatefulWidget {
  const ListeEtudiantsPage({super.key});

  @override
  State<ListeEtudiantsPage> createState() => _ListeEtudiantsPageState();
}

class _ListeEtudiantsPageState extends State<ListeEtudiantsPage> {
  static const String _cleStockage = 'itma_etudiants_v1';

  List<Etudiant> _etudiants = [];
  String _recherche = '';
  String _filtreFiliere = 'Toutes';
  bool _chargement = true;

  final List<String> _optionsFiltre = [
    'Toutes',
    'Informatique, Réseaux et Télécoms (IRT)',
    'Génie Logiciel & Développement Web',
    'Finance, Comptabilité et Audit',
    'Marketing & Management',
    'Gestion des Ressources Humaines',
  ];

  @override
  void initState() {
    super.initState();
    _chargerEtudiants();
  }

  Future<void> _chargerEtudiants() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_cleStockage);

    if (rawList != null) {
      final decoded = rawList
          .map((item) => Etudiant.fromJson(jsonDecode(item) as Map<String, dynamic>))
          .toList();
      setState(() {
        _etudiants = decoded;
        _chargement = false;
      });
    } else {
      final exemples = [
        Etudiant(
          id: '1',
          matricule: 'ITMA-2026-001',
          nom: 'DEMBELE',
          prenom: 'Zeinabou',
          filiere: 'Informatique, Réseaux et Télécoms (IRT)',
          niveau: 'Licence 2',
          telephone: '+223 76 11 22 33',
          moyenne: 15.4,
        ),
        Etudiant(
          id: '2',
          matricule: 'ITMA-2026-002',
          nom: 'COULIBALY',
          prenom: 'Moussa',
          filiere: 'Génie Logiciel & Développement Web',
          niveau: 'Licence 2',
          telephone: '+223 66 44 55 66',
          moyenne: 13.8,
        ),
        Etudiant(
          id: '3',
          matricule: 'ITMA-2026-003',
          nom: 'TRAORE',
          prenom: 'Aminata',
          filiere: 'Finance, Comptabilité et Audit',
          niveau: 'Licence 1',
          telephone: '+223 70 88 99 00',
          moyenne: 12.2,
        ),
      ];
      setState(() {
        _etudiants = exemples;
        _chargement = false;
      });
      await _sauvegarderEtudiants();
    }
  }

  Future<void> _sauvegarderEtudiants() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = _etudiants.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList(_cleStockage, encoded);
  }

  Future<void> _ajouterEtudiant() async {
    final nouveau = await Navigator.push<Etudiant>(
      context,
      MaterialPageRoute(builder: (_) => const FormulaireEtudiant()),
    );
    if (nouveau != null) {
      setState(() => _etudiants.insert(0, nouveau));
      await _sauvegarderEtudiants();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${nouveau.prenom} ${nouveau.nom} ajouté.')),
        );
      }
    }
  }

  Future<void> _modifierEtudiant(Etudiant etudiant) async {
    final index = _etudiants.indexWhere((e) => e.id == etudiant.id);
    if (index == -1) return;

    final modifie = await Navigator.push<Etudiant>(
      context,
      MaterialPageRoute(
        builder: (_) => FormulaireEtudiant(etudiantExist: etudiant),
      ),
    );
    if (modifie != null) {
      setState(() => _etudiants[index] = modifie);
      await _sauvegarderEtudiants();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Fiche de ${modifie.nom} mise à jour.')),
        );
      }
    }
  }

  Future<void> _supprimerEtudiant(Etudiant etudiant) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text(
          'Supprimer ${etudiant.prenom} ${etudiant.nom} (${etudiant.matricule}) ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirme == true) {
      setState(() => _etudiants.removeWhere((e) => e.id == etudiant.id));
      await _sauvegarderEtudiants();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Étudiant supprimé.')),
        );
      }
    }
  }

  List<Etudiant> get _etudiantsFiltres {
    return _etudiants.where((e) {
      final matchFiliere =
          _filtreFiliere == 'Toutes' || e.filiere == _filtreFiliere;
      final q = _recherche.trim().toLowerCase();
      final matchRecherche = q.isEmpty ||
          e.nom.toLowerCase().contains(q) ||
          e.prenom.toLowerCase().contains(q) ||
          e.matricule.toLowerCase().contains(q);
      return matchFiliere && matchRecherche;
    }).toList();
  }

  double get _moyenneGenerale {
    if (_etudiants.isEmpty) return 0;
    final somme = _etudiants.fold<double>(0, (acc, e) => acc + e.moyenne);
    return somme / _etudiants.length;
  }

  @override
  Widget build(BuildContext context) {
    final liste = _etudiantsFiltres;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ITMA — Gestion Étudiants',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              'Institut Privé Africain de Technologies et de Management',
              style: TextStyle(fontSize: 11),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
      ),
      body: _chargement
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  color: const Color(0xFFE3F2FD),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatBadge(
                        label: 'Étudiants',
                        valeur: '${_etudiants.length}',
                      ),
                      _StatBadge(
                        label: 'Affichés',
                        valeur: '${liste.length}',
                      ),
                      _StatBadge(
                        label: 'Moyenne /20',
                        valeur: _moyenneGenerale.toStringAsFixed(2),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
                  child: TextField(
                    onChanged: (val) => setState(() => _recherche = val),
                    decoration: InputDecoration(
                      hintText: 'Rechercher par nom, prénom ou matricule...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      isDense: true,
                    ),
                  ),
                ),
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    scrollDirection: Axis.horizontal,
                    itemCount: _optionsFiltre.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, idx) {
                      final option = _optionsFiltre[idx];
                      final selectionne = _filtreFiliere == option;
                      return ChoiceChip(
                        label: Text(
                          option,
                          style: const TextStyle(fontSize: 12),
                        ),
                        selected: selectionne,
                        onSelected: (_) =>
                            setState(() => _filtreFiliere = option),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: liste.isEmpty
                      ? const Center(
                          child: Text('Aucun étudiant trouvé.'),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: liste.length,
                          itemBuilder: (context, index) {
                            final e = liste[index];
                            final estAdmis = e.moyenne >= 10;

                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              elevation: 2,
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                leading: CircleAvatar(
                                  backgroundColor: estAdmis
                                      ? const Color(0xFF0D47A1)
                                      : Colors.orange.shade800,
                                  foregroundColor: Colors.white,
                                  child: Text(
                                    e.nom.isNotEmpty ? e.nom[0] : '?',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  '${e.nom} ${e.prenom}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text('${e.matricule} • ${e.niveau}'),
                                    Text(
                                      e.filiere,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Tél : ${e.telephone}  |  Moyenne : ${e.moyenne.toStringAsFixed(2)}/20',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: estAdmis
                                            ? Colors.green.shade800
                                            : Colors.red.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                                trailing: PopupMenuButton<String>(
                                  onSelected: (action) {
                                    if (action == 'edit') {
                                      _modifierEtudiant(e);
                                    } else if (action == 'delete') {
                                      _supprimerEtudiant(e);
                                    }
                                  },
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Row(
                                        children: [
                                          Icon(Icons.edit, size: 18),
                                          SizedBox(width: 8),
                                          Text('Modifier'),
                                        ],
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.delete,
                                            size: 18,
                                            color: Colors.red,
                                          ),
                                          SizedBox(width: 8),
                                          Text(
                                            'Supprimer',
                                            style: TextStyle(color: Colors.red),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _ajouterEtudiant,
        icon: const Icon(Icons.person_add),
        label: const Text('Ajouter'),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  final String label;
  final String valeur;

  const _StatBadge({required this.label, required this.valeur});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          valeur,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0D47A1),
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Colors.black87),
        ),
      ],
    );
  }
}import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'etudiant.dart';
import 'formulaire_etudiant.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ItmaGestionApp());
}

class ItmaGestionApp extends StatelessWidget {
  const ItmaGestionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ITMA - Gestion des Étudiants',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0D47A1),
          primary: const Color(0xFF0D47A1),
        ),
        useMaterial3: true,
      ),
      home: const ListeEtudiantsPage(),
    );
  }
}

class ListeEtudiantsPage extends StatefulWidget {
  const ListeEtudiantsPage({super.key});

  @override
  State<ListeEtudiantsPage> createState() => _ListeEtudiantsPageState();
}

class _ListeEtudiantsPageState extends State<ListeEtudiantsPage> {
  static const String _cleStockage = 'itma_etudiants_v1';

  List<Etudiant> _etudiants = [];
  String _recherche = '';
  String _filtreFiliere = 'Toutes';
  bool _chargement = true;

  final List<String> _optionsFiltre = [
    'Toutes',
    'Informatique, Réseaux et Télécoms (IRT)',
    'Génie Logiciel & Développement Web',
    'Finance, Comptabilité et Audit',
    'Marketing & Management',
    'Gestion des Ressources Humaines',
  ];

  @override
  void initState() {
    super.initState();
    _chargerEtudiants();
  }

  Future<void> _chargerEtudiants() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_cleStockage);

    if (rawList != null) {
      final decoded = rawList
          .map((item) => Etudiant.fromJson(jsonDecode(item) as Map<String, dynamic>))
          .toList();
      setState(() {
        _etudiants = decoded;
        _chargement = false;
      });
    } else {
      final exemples = [
        Etudiant(
          id: '1',
          matricule: 'ITMA-2026-001',
          nom: 'DEMBELE',
          prenom: 'Zeinabou',
          filiere: 'Informatique, Réseaux et Télécoms (IRT)',
          niveau: 'Licence 2',
          telephone: '+223 76 11 22 33',
          moyenne: 15.4,
        ),
        Etudiant(
          id: '2',
          matricule: 'ITMA-2026-002',
          nom: 'COULIBALY',
          prenom: 'Moussa',
          filiere: 'Génie Logiciel & Développement Web',
          niveau: 'Licence 2',
          telephone: '+223 66 44 55 66',
          moyenne: 13.8,
        ),
        Etudiant(
          id: '3',
          matricule: 'ITMA-2026-003',
          nom: 'TRAORE',
          prenom: 'Aminata',
          filiere: 'Finance, Comptabilité et Audit',
          niveau: 'Licence 1',
          telephone: '+223 70 88 99 00',
          moyenne: 12.2,
        ),
      ];
      setState(() {
        _etudiants = exemples;
        _chargement = false;
      });
      await _sauvegarderEtudiants();
    }
  }

  Future<void> _sauvegarderEtudiants() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = _etudiants.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList(_cleStockage, encoded);
  }

  Future<void> _ajouterEtudiant() async {
    final nouveau = await Navigator.push<Etudiant>(
      context,
      MaterialPageRoute(builder: (_) => const FormulaireEtudiant()),
    );
    if (nouveau != null) {
      setState(() => _etudiants.insert(0, nouveau));
      await _sauvegarderEtudiants();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${nouveau.prenom} ${nouveau.nom} ajouté.')),
        );
      }
    }
  }

  Future<void> _modifierEtudiant(Etudiant etudiant) async {
    final index = _etudiants.indexWhere((e) => e.id == etudiant.id);
    if (index == -1) return;

    final modifie = await Navigator.push<Etudiant>(
      context,
      MaterialPageRoute(
        builder: (_) => FormulaireEtudiant(etudiantExist: etudiant),
      ),
    );
    if (modifie != null) {
      setState(() => _etudiants[index] = modifie);
      await _sauvegarderEtudiants();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Fiche de ${modifie.nom} mise à jour.')),
        );
      }
    }
  }

  Future<void> _supprimerEtudiant(Etudiant etudiant) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text(
          'Supprimer ${etudiant.prenom} ${etudiant.nom} (${etudiant.matricule}) ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirme == true) {
      setState(() => _etudiants.removeWhere((e) => e.id == etudiant.id));
      await _sauvegarderEtudiants();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Étudiant supprimé.')),
        );
      }
    }
  }

  List<Etudiant> get _etudiantsFiltres {
    return _etudiants.where((e) {
      final matchFiliere =
          _filtreFiliere == 'Toutes' || e.filiere == _filtreFiliere;
      final q = _recherche.trim().toLowerCase();
      final matchRecherche = q.isEmpty ||
          e.nom.toLowerCase().contains(q) ||
          e.prenom.toLowerCase().contains(q) ||
          e.matricule.toLowerCase().contains(q);
      return matchFiliere && matchRecherche;
    }).toList();
  }

  double get _moyenneGenerale {
    if (_etudiants.isEmpty) return 0;
    final somme = _etudiants.fold<double>(0, (acc, e) => acc + e.moyenne);
    return somme / _etudiants.length;
  }

  @override
  Widget build(BuildContext context) {
    final liste = _etudiantsFiltres;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ITMA — Gestion Étudiants',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              'Institut Privé Africain de Technologies et de Management',
              style: TextStyle(fontSize: 11),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
      ),
      body: _chargement
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  color: const Color(0xFFE3F2FD),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatBadge(
                        label: 'Étudiants',
                        valeur: '${_etudiants.length}',
                      ),
                      _StatBadge(
                        label: 'Affichés',
                        valeur: '${liste.length}',
                      ),
                      _StatBadge(
                        label: 'Moyenne /20',
                        valeur: _moyenneGenerale.toStringAsFixed(2),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
                  child: TextField(
                    onChanged: (val) => setState(() => _recherche = val),
                    decoration: InputDecoration(
                      hintText: 'Rechercher par nom, prénom ou matricule...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      isDense: true,
                    ),
                  ),
                ),
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    scrollDirection: Axis.horizontal,
                    itemCount: _optionsFiltre.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, idx) {
                      final option = _optionsFiltre[idx];
                      final selectionne = _filtreFiliere == option;
                      return ChoiceChip(
                        label: Text(
                          option,
                          style: const TextStyle(fontSize: 12),
                        ),
                        selected: selectionne,
                        onSelected: (_) =>
                            setState(() => _filtreFiliere = option),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: liste.isEmpty
                      ? const Center(
                          child: Text('Aucun étudiant trouvé.'),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: liste.length,
                          itemBuilder: (context, index) {
                            final e = liste[index];
                            final estAdmis = e.moyenne >= 10;

                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              elevation: 2,
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                leading: CircleAvatar(
                                  backgroundColor: estAdmis
                                      ? const Color(0xFF0D47A1)
                                      : Colors.orange.shade800,
                                  foregroundColor: Colors.white,
                                  child: Text(
                                    e.nom.isNotEmpty ? e.nom[0] : '?',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  '${e.nom} ${e.prenom}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text('${e.matricule} • ${e.niveau}'),
                                    Text(
                                      e.filiere,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Tél : ${e.telephone}  |  Moyenne : ${e.moyenne.toStringAsFixed(2)}/20',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: estAdmis
                                            ? Colors.green.shade800
                                            : Colors.red.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                                trailing: PopupMenuButton<String>(
                                  onSelected: (action) {
                                    if (action == 'edit') {
                                      _modifierEtudiant(e);
                                    } else if (action == 'delete') {
                                      _supprimerEtudiant(e);
                                    }
                                  },
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Row(
                                        children: [
                                          Icon(Icons.edit, size: 18),
                                          SizedBox(width: 8),
                                          Text('Modifier'),
                                        ],
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.delete,
                                            size: 18,
                                            color: Colors.red,
                                          ),
                                          SizedBox(width: 8),
                                          Text(
                                            'Supprimer',
                                            style: TextStyle(color: Colors.red),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _ajouterEtudiant,
        icon: const Icon(Icons.person_add),
        label: const Text('Ajouter'),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  final String label;
  final String valeur;

  const _StatBadge({required this.label, required this.valeur});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          valeur,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0D47A1),
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Colors.black87),
        ),
      ],
    );
  }
}