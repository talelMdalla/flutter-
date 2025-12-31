class ReviewModel {
  final String id;
  final int stars; // Étoiles 0-5
  final String comment; // Texte commentaire
  final String createdAt; // Date création
  final String clientNom; // Nom client (flat)
  final String clientPrenom; // Prénom client (flat)
  final String? clientProfileImage; // Photo client (flat)
  final String workerId; // ID worker (flat)

  ReviewModel({
    required this.id,
    required this.stars,
    required this.comment,
    required this.createdAt,
    required this.clientNom,
    required this.clientPrenom,
    this.clientProfileImage,
    required this.workerId,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id']?.toString() ?? '',
      stars: (json['stars'] ?? 0).toInt(), // Défaut 0 si null
      comment: json['comment']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
      clientNom: json['clientNom']?.toString() ?? 'Anonyme',
      clientPrenom: json['clientPrenom']?.toString() ?? '',
      clientProfileImage: json['clientProfileImage']?.toString(),
      workerId: json['workerId']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'stars': stars,
        'comment': comment,
        'createdAt': createdAt,
        'clientNom': clientNom,
        'clientPrenom': clientPrenom,
        'clientProfileImage': clientProfileImage,
        'workerId': workerId,
      };
}
