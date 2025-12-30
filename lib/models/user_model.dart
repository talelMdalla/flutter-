class UserModel {
  final String id;
  final String nom;
  final String prenom;
  final String email;
  final String type;
  final String dateNaissance;
  final String adresse;
  final String phone;
  final String password; // ✅ Password pour register (encodé backend)
  final String? category;
  final String? description;
  final String? governorate;
  final String? profileImage; // ✅ Chemin image (ex. "/uploads/uuid.jpg")

  UserModel({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    required this.type,
    required this.dateNaissance,
    required this.adresse,
    required this.phone,
    required this.password, // ✅ Requis pour register
    this.category,
    this.description,
    this.governorate,
    this.profileImage,
  });

  Map<String, dynamic> toJson() => {
        'nom': nom,
        'prenom': prenom,
        'email': email,
        'type': type,
        'dateNaissance': dateNaissance,
        'adresse': adresse,
        'phone': phone,
        'password':
            password, // ✅ Fix : Ajout password (envoyé pour register, encodé backend)
        'category': category,
        'governorate': governorate,
        'description': description,
        // profileImage pas dans toJson (upload séparé)
      };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id']?.toString() ?? '',
        nom: json['nom'] ?? '',
        prenom: json['prenom'] ?? '',
        email: json['email'] ?? '',
        type: json['type'] ?? '',
        dateNaissance: json['dateNaissance'] ?? '',
        adresse: json['adresse'] ?? '',
        phone: json['phone'] ?? '',
        password: json['password'] ?? '', // ✅ De backend (mais masqué en UI)
        category: json['category'],
        governorate: json['governorate'],
        description: json['description'],
        profileImage: json['profileImage'], // De backend response
      );
}
