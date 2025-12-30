import 'user_model.dart'; // Import pour user commenter

class CommentModel {
  final String id;
  final String text;
  final String createdAt;
  final UserModel user; // User commenter (nom/prénom/photo)

  CommentModel({
    required this.id,
    required this.text,
    required this.createdAt,
    required this.user,
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) => CommentModel(
        id: json['id'].toString(),
        text: json['text'] ?? '',
        createdAt: json['createdAt'] ?? '',
        user: UserModel.fromJson(json['user'] ?? {}), // Parse user nested
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'createdAt': createdAt,
        'user': user.toJson(),
      };
}
