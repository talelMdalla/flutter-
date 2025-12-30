import 'application_model.dart';
import 'user_model.dart'; // Import pour author

class PublicationModel {
  final String id;
  final String authorId;
  final String authorNom; // Nom author (worker)
  final String authorPrenom; // Prénom author
  final String authorProfileImage; // Photo author
  final String content;
  final String imageUrl; // Image publication si ajoutée
  final String createdAt;
  final int likesCount; // Nb likes
  final int commentsCount; // Nb comments
  final List<ApplicationModel> applications; // Inchangé pour postuler

  PublicationModel({
    required this.id,
    required this.authorId,
    required this.authorNom,
    required this.authorPrenom,
    required this.authorProfileImage,
    required this.content,
    this.imageUrl = '', // Défaut vide
    required this.createdAt,
    this.likesCount = 0, // Défaut 0
    this.commentsCount = 0, // Défaut 0
    required this.applications,
  });

  factory PublicationModel.fromJson(Map<String, dynamic>? json) {
    // ✅ Fix : Debug print pour voir JSON author
    print('Debug fromJson author: ${json?['author']}');
    print('Debug fromJson authorNom: ${json?['author']?['nom']}');
    print('Debug fromJson authorPrenom: ${json?['author']?['prenom']}');
    print(
        'Debug fromJson authorProfileImage: ${json?['author']?['profileImage']}');
    return PublicationModel(
      id: json?['id']?.toString() ?? '',
      authorId: json?['author']?['id']?.toString() ?? '',
      authorNom: json?['author']?['nom']?.toString() ?? '',
      authorPrenom: json?['author']?['prenom']?.toString() ?? '',
      authorProfileImage: json?['author']?['profileImage']?.toString() ?? '',
      content: json?['content']?.toString() ?? '',
      imageUrl: json?['imageUrl']?.toString() ?? '',
      createdAt: json?['createdAt']?.toString() ?? '',
      likesCount: (json?['likesCount'] ?? 0).toInt(),
      commentsCount: (json?['commentsCount'] ?? 0).toInt(),
      applications: (json?['applications'] as List<dynamic>? ?? [])
          .map((a) => ApplicationModel.fromJson(a as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'authorId': authorId,
        'content': content,
        'imageUrl': imageUrl,
        'createdAt': createdAt,
        'likesCount': likesCount,
        'commentsCount': commentsCount,
        'applications': applications.map((a) => a.toJson()).toList(),
      };
}
