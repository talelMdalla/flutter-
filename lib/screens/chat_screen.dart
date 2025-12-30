import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // ✅ Nouveau : Pour camera/gallery
import 'dart:io'; // ✅ Pour File image
import '../utils/colors.dart';
import '../models/message_model.dart';
import '../services/api_service.dart';

class ChatScreen extends StatefulWidget {
  final String currentUserId; // ID utilisateur actuel (client/worker)
  final String otherUserId;
  final String otherUserName;
  final String otherProfileImage; // Photo contact pour AppBar

  const ChatScreen({
    Key? key,
    required this.currentUserId,
    required this.otherUserId,
    required this.otherUserName,
    required this.otherProfileImage,
  }) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  List<MessageModel> _messages = [];
  bool _isLoading = true;
  File? _selectedImage; // ✅ Nouveau : Image sélectionnée

  @override
  void initState() {
    super.initState();
    _loadConversation();
  }

  Future<void> _loadConversation() async {
    setState(() => _isLoading = true);
    try {
      _messages = await ApiService.getConversation(
          widget.currentUserId, widget.otherUserId);
      // Tri par sentAt asc (anciens en haut)
      _messages.sort((a, b) => a.sentAt.compareTo(b.sentAt));
      setState(() => _isLoading = false);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erreur: $e')));
      setState(() => _isLoading = false);
    }
  }

  // ✅ Nouveau : Pick image camera
  Future<void> _pickImageFromCamera() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      setState(() => _selectedImage = File(image.path));
      await _sendMessageWithImage(); // Envoi direct
    }
  }

  // ✅ Nouveau : Pick image gallery
  Future<void> _pickImageFromGallery() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _selectedImage = File(image.path));
      await _sendMessageWithImage(); // Envoi direct
    }
  }

  // ✅ Nouveau : Envoi message avec image (multipart)
  Future<void> _sendMessageWithImage() async {
    if (_selectedImage != null) {
      try {
        await ApiService.sendMessageWithImage(
          widget.currentUserId,
          widget.otherUserId,
          _messageController.text.isEmpty
              ? ''
              : _messageController.text, // Texte optionnel
          _selectedImage!, // File image
        );
        _messageController.clear();
        setState(() => _selectedImage = null); // Clear image
        _loadConversation(); // Refresh
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur envoi photo: $e')),
        );
      }
    } else if (_messageController.text.isNotEmpty) {
      await _sendMessage(); // Texte seul
    }
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.isEmpty) return;
    try {
      await ApiService.sendMessage(
          widget.currentUserId, widget.otherUserId, _messageController.text);
      _messageController.clear();
      _loadConversation(); // Refresh pour voir nouveau message
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erreur envoi: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () =>
              Navigator.pop(context), // ✅ Nouveau : Flèche retour à gauche
        ),
        title: Row(
          children: [
            CircleAvatar(
              backgroundImage: widget.otherProfileImage.isNotEmpty
                  ? NetworkImage(ApiService.fileUrl(widget.otherProfileImage))
                  : null,
              child: widget.otherProfileImage.isEmpty
                  ? Text(widget.otherUserName[0].toUpperCase())
                  : null,
            ),
            const SizedBox(width: 8), // Espacement
            Expanded(
              child: Text(
                widget.otherUserName,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _messages.isEmpty
                    ? const Center(child: Text('Aucun message'))
                    : ListView.builder(
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          final message = _messages[index];
                          final isMe = message.senderId == widget.currentUserId;
                          return Align(
                            alignment: isMe
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              margin: const EdgeInsets.symmetric(
                                  vertical: 4, horizontal: 8),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color:
                                    isMe ? Colors.blue : Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: isMe
                                    ? CrossAxisAlignment.end
                                    : CrossAxisAlignment.start,
                                children: [
                                  if (message.imageUrl.isNotEmpty) ...[
                                    // ✅ Nouveau : Affichage photo
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.network(
                                        ApiService.fileUrl(message.imageUrl),
                                        width: 200,
                                        height: 200,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) =>
                                                const Icon(
                                                    Icons.image_not_supported,
                                                    size: 50),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                  ],
                                  Text(
                                    message.content,
                                    style: TextStyle(
                                      color:
                                          isMe ? Colors.white : Colors.black87,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    message.sentAt,
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: isMe
                                          ? Colors.white70
                                          : Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                // ✅ Nouveau : Icons camera/gallery à gauche
                IconButton(
                  icon: const Icon(Icons.camera_alt, color: AppColors.primary),
                  onPressed: _pickImageFromCamera,
                  tooltip: 'Camera',
                ),
                IconButton(
                  icon:
                      const Icon(Icons.photo_library, color: AppColors.primary),
                  onPressed: _pickImageFromGallery,
                  tooltip: 'Galerie',
                ),
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Tapez un message...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    onSubmitted: (_) =>
                        _sendMessageWithImage(), // Avec image si sélectionnée
                  ),
                ),
                const SizedBox(width: 8),
                FloatingActionButton(
                  onPressed:
                      _sendMessageWithImage, // Avec image si sélectionnée
                  mini: true,
                  child: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
