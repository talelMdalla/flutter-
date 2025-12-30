import '../models/user_model.dart';

class WorkerModel {
  final bool isAvailable;
  final String? dateNaissance;
  final double rating;
  final String description;
  final double pricePerHour;
  final String nom;
  final List<String> skills;
  final String phone;
  final int reviewCount;
  final String governorate;
  final String location;
  final String id;
  final String category;
  final String prenom;
  final UserModel user;
  final String email;
  final String? profileImage; // ✅ Chemin photo de l'user (de backend JSON)

  WorkerModel({
    required this.isAvailable,
    this.dateNaissance,
    required this.rating,
    required this.description,
    required this.pricePerHour,
    required this.nom,
    required this.skills,
    required this.phone,
    required this.reviewCount,
    required this.governorate,
    required this.location,
    required this.id,
    required this.category,
    required this.prenom,
    required this.user,
    required this.email,
    this.profileImage, // ✅ Nouveau
  });

  Map<String, dynamic> toJson() => {
        'isAvailable': isAvailable,
        'dateNaissance': dateNaissance,
        'rating': rating,
        'description': description,
        'pricePerHour': pricePerHour,
        'nom': nom,
        'skills': skills,
        'phone': phone,
        'reviewCount': reviewCount,
        'governorate': governorate,
        'location': location,
        'id': id,
        'category': category,
        'prenom': prenom,
        'user': user.toJson(),
        'email': email,
        'profileImage': profileImage, // ✅ Nouveau
      };

  factory WorkerModel.fromJson(Map<String, dynamic> json) => WorkerModel(
        isAvailable: json['isAvailable'] ?? false,
        dateNaissance: json['dateNaissance'],
        rating: (json['rating'] ?? 0.0).toDouble(),
        description: json['description'] ?? '',
        pricePerHour: (json['pricePerHour'] ?? 0.0).toDouble(),
        nom: json['nom'] ?? '',
        skills: List<String>.from(json['skills'] ?? []),
        phone: json['phone'] ?? '',
        reviewCount: json['reviewCount'] ?? 0,
        governorate: json['governorate'] ?? '',
        location: json['location'] ?? '',
        id: json['id']?.toString() ?? '',
        category: json['category'] ?? '',
        prenom: json['prenom'] ?? '',
        user: UserModel.fromJson(json['user'] ?? {}),
        email: json['email'] ?? '',
        profileImage: json['user']?['profileImage'] ??
            json[
                'profileImage'], // ✅ Fix renforcé : Prend de user ou direct, null-safe
      );
}
