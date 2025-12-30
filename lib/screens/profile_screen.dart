import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../utils/colors.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

class ProfileScreen extends StatefulWidget {
  final UserModel user;
  final ValueChanged<UserModel>? onUserChanged;

  const ProfileScreen({Key? key, required this.user, this.onUserChanged})
      : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late UserModel _user;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _user = widget.user;
  }

  Future<void> _pickAndUpload() async {
    try {
      final picker = ImagePicker();
      final XFile? picked =
          await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
      if (picked == null) return;
      setState(() => _isUploading = true);
      final file = File(picked.path);
      final res = await ApiService.uploadProfileImage(_user.email, file);
      if (res['success'] == true) {
        final path = res['path']?.toString() ?? '';
        final updated = UserModel(
          id: _user.id,
          nom: _user.nom,
          prenom: _user.prenom,
          email: _user.email,
          type: _user.type,
          dateNaissance: _user.dateNaissance,
          adresse: _user.adresse,
          phone: _user.phone,
          password: _user.password,
          category: _user.category,
          description: _user.description,
          governorate: _user.governorate,
          profileImage: path,
        );
        setState(() => _user = updated);
        widget.onUserChanged?.call(updated);
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Photo de profil mise à jour')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Erreur upload: ${res['message'] ?? 'unknown'}')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erreur: $e')));
    } finally {
      setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Photo profil
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundImage: _user.profileImage != null &&
                            _user.profileImage!.isNotEmpty
                        ? NetworkImage(ApiService.fileUrl(_user.profileImage))
                        : null,
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: _user.profileImage == null ||
                            _user.profileImage!.isEmpty
                        ? Text(
                            _user.prenom.isNotEmpty
                                ? _user.prenom[0].toUpperCase()
                                : 'U',
                            style: const TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary),
                          )
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: _isUploading ? null : _pickAndUpload,
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: AppColors.primary,
                        child: _isUploading
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.edit,
                                color: Colors.white, size: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Infos user (style Facebook)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      '${_user.prenom} ${_user.nom}',
                      style: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text('Type: ${_user.type}',
                        style: TextStyle(color: Colors.grey[600])),
                    const SizedBox(height: 16),
                    _buildInfoRow(Icons.email, 'Email', _user.email),
                    _buildInfoRow(Icons.phone, 'Téléphone',
                        _user.phone.isEmpty ? 'Non renseigné' : _user.phone),
                    _buildInfoRow(Icons.location_on, 'Adresse',
                        _user.adresse ?? 'Non renseignée'),
                    _buildInfoRow(
                        Icons.cake, 'Date de naissance', _user.dateNaissance),
                    if (_user.type == 'WORKER') ...[
                      const SizedBox(height: 8),
                      _buildInfoRow(Icons.work, 'Catégorie',
                          _user.category ?? 'Non renseignée'),
                      _buildInfoRow(Icons.description, 'Description',
                          _user.description ?? 'Non renseignée'),
                      _buildInfoRow(Icons.location_city, 'Gouvernorat',
                          _user.governorate ?? 'Non renseigné'),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Bouton logout
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await ApiService.logout();
                  Navigator.pushReplacementNamed(context, '/login');
                },
                icon: const Icon(Icons.logout),
                label: const Text('Déconnexion'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14)),
                Text(value, style: TextStyle(color: Colors.grey[600])),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
