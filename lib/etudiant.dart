class Etudiant {
  String id;
  String matricule;
  String nom;
  String prenom;
  String filiere;
  String niveau;
  String telephone;
  double moyenne;

  Etudiant({
    required this.id,
    required this.matricule,
    required this.nom,
    required this.prenom,
    required this.filiere,
    required this.niveau,
    required this.telephone,
    required this.moyenne,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'matricule': matricule,
        'nom': nom,
        'prenom': prenom,
        'filiere': filiere,
        'niveau': niveau,
        'telephone': telephone,
        'moyenne': moyenne,
      };

  factory Etudiant.fromJson(Map<String, dynamic> json) => Etudiant(
        id: json['id'] as String,
        matricule: json['matricule'] as String,
        nom: json['nom'] as String,
        prenom: json['prenom'] as String,
        filiere: json['filiere'] as String,
        niveau: json['niveau'] as String,
        telephone: json['telephone'] as String,
        moyenne: (json['moyenne'] as num).toDouble(),
      );
}class Etudiant {
  String id;
  String matricule;
  String nom;
  String prenom;
  String filiere;
  String niveau;
  String telephone;
  double moyenne;

  Etudiant({
    required this.id,
    required this.matricule,
    required this.nom,
    required this.prenom,
    required this.filiere,
    required this.niveau,
    required this.telephone,
    required this.moyenne,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'matricule': matricule,
        'nom': nom,
        'prenom': prenom,
        'filiere': filiere,
        'niveau': niveau,
        'telephone': telephone,
        'moyenne': moyenne,
      };

  factory Etudiant.fromJson(Map<String, dynamic> json) => Etudiant(
        id: json['id'] as String,
        matricule: json['matricule'] as String,
        nom: json['nom'] as String,
        prenom: json['prenom'] as String,
        filiere: json['filiere'] as String,
        niveau: json['niveau'] as String,
        telephone: json['telephone'] as String,
        moyenne: (json['moyenne'] as num).toDouble(),
      );
}class Etudiant {
  String id;
  String matricule;
  String nom;
  String prenom;
  String filiere;
  String niveau;
  String telephone;
  double moyenne;

  Etudiant({
    required this.id,
    required this.matricule,
    required this.nom,
    required this.prenom,
    required this.filiere,
    required this.niveau,
    required this.telephone,
    required this.moyenne,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'matricule': matricule,
        'nom': nom,
        'prenom': prenom,
        'filiere': filiere,
        'niveau': niveau,
        'telephone': telephone,
        'moyenne': moyenne,
      };

  factory Etudiant.fromJson(Map<String, dynamic> json) => Etudiant(
        id: json['id'] as String,
        matricule: json['matricule'] as String,
        nom: json['nom'] as String,
        prenom: json['prenom'] as String,
        filiere: json['filiere'] as String,
        niveau: json['niveau'] as String,
        telephone: json['telephone'] as String,
        moyenne: (json['moyenne'] as num).toDouble(),
      );
}class Etudiant {
  String id;
  String matricule;
  String nom;
  String prenom;
  String filiere;
  String niveau;
  String telephone;
  double moyenne;

  Etudiant({
    required this.id,
    required this.matricule,
    required this.nom,
    required this.prenom,
    required this.filiere,
    required this.niveau,
    required this.telephone,
    required this.moyenne,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'matricule': matricule,
        'nom': nom,
        'prenom': prenom,
        'filiere': filiere,
        'niveau': niveau,
        'telephone': telephone,
        'moyenne': moyenne,
      };

  factory Etudiant.fromJson(Map<String, dynamic> json) => Etudiant(
        id: json['id'] as String,
        matricule: json['matricule'] as String,
        nom: json['nom'] as String,
        prenom: json['prenom'] as String,
        filiere: json['filiere'] as String,
        niveau: json['niveau'] as String,
        telephone: json['telephone'] as String,
        moyenne: (json['moyenne'] as num).toDouble(),
      );
}