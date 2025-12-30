import 'user_model.dart';

class MessageModel {
  final String id;
  final String senderId;
  final String receiverId;
  final UserModel? sender;
  final UserModel? receiver;
  final String content;
  final String imageUrl; // ✅ Fix : Ajoute URL photo (défaut '')
  final String sentAt;
  final bool isRead;

  MessageModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    this.sender,
    this.receiver,
    required this.content,
    this.imageUrl = '', // ✅ Nouveau : Défaut vide
    required this.sentAt,
    required this.isRead,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) => MessageModel(
        id: json['id']?.toString() ?? '',
        senderId: json['sender'] != null
            ? json['sender']['id'].toString()
            : (json['senderId']?.toString() ?? ''),
        receiverId: json['receiver'] != null
            ? json['receiver']['id'].toString()
            : (json['receiverId']?.toString() ?? ''),
        sender:
            json['sender'] != null ? UserModel.fromJson(json['sender']) : null,
        receiver: json['receiver'] != null
            ? UserModel.fromJson(json['receiver'])
            : null,
        content: json['content'] ?? '',
        imageUrl: json['imageUrl']?.toString() ?? '', // ✅ Parse imageUrl
        sentAt: json['sentAt'] ?? '',
        isRead: json['isRead'] ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'senderId': senderId,
        'receiverId': receiverId,
        'content': content,
        'imageUrl': imageUrl, // ✅ Inclut imageUrl pour envoi
        'sentAt': sentAt,
        'isRead': isRead,
      };
}
