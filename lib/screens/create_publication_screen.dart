import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../utils/colors.dart';
import '../services/api_service.dart';

class CreatePublicationScreen extends StatefulWidget {
  final String userId; // ✅ Fix : Reçoit userId pour authorId

  const CreatePublicationScreen({Key? key, required this.userId})
      : super(key: key);

  @override
  State<CreatePublicationScreen> createState() =>
      _CreatePublicationScreenState();
}

class _CreatePublicationScreenState extends State<CreatePublicationScreen> {
  final TextEditingController _contentController = TextEditingController();
  File? _selectedImage;
  bool _isLoading = false;

  // Pick image gallery (pour publication)
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _selectedImage = File(image.path));
    }
  }

  Future<void> _sharePublication() async {
    if (_contentController.text.isEmpty && _selectedImage == null) return;
    setState(() => _isLoading = true);
    try {
      await ApiService.createPublicationWithImage(
        widget.userId, // ✅ Fix : Utilise userId réel pour authorId
        _contentController.text,
        _selectedImage,
      );
      Navigator.pop(context); // Back Accueil
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Publication partagée !')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Créer Publication'),
        backgroundColor: AppColors.primary,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _sharePublication,
            child: const Text('Partager',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Texte
            TextField(
              controller: _contentController,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: 'Quoi de neuf ?',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            // Image preview
            if (_selectedImage != null) ...[
              Image.file(_selectedImage!,
                  height: 200, width: double.infinity, fit: BoxFit.cover),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () => setState(() => _selectedImage = null),
                icon: const Icon(Icons.delete),
                label: const Text('Supprimer'),
              ),
            ] else ...[
              OutlinedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.add_photo_alternate),
                label: const Text('Ajouter photo'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
