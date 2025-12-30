import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // Pour sélection galerie
import 'dart:io'; // Pour File image
import '../utils/colors.dart';
import '../widgets/custom_button.dart'; // Assumé existant, sinon remplace par ElevatedButton
import '../services/api_service.dart';
import '../models/user_model.dart';
import 'home_screen.dart'; // Navigation après succès

class ClientRegisterScreen extends StatefulWidget {
  const ClientRegisterScreen({Key? key}) : super(key: key);

  @override
  State<ClientRegisterScreen> createState() => _ClientRegisterScreenState();
}

class _ClientRegisterScreenState extends State<ClientRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _prenomController = TextEditingController();
  final _adresseController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  DateTime? _selectedDate;
  bool _isLoading = false;
  File? _selectedImage; // ✅ Nouveau : Image sélectionnée locale
  final ImagePicker _picker = ImagePicker(); // ✅ Nouveau : Picker pour galerie

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _adresseController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: AppColors.primary)),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  // ✅ Nouveau : Sélectionner image depuis galerie
  Future<void> _pickImage() async {
    final XFile? pickedImage =
        await _picker.pickImage(source: ImageSource.gallery);
    if (pickedImage != null) {
      setState(() => _selectedImage = File(pickedImage.path));
    }
  }

  // ✅ Nouveau : Upload image après inscription
  // Upload image and return the uploaded path (or null)
  Future<String?> _uploadImage(String userEmail) async {
    if (_selectedImage == null) return null;
    final response =
        await ApiService.uploadProfileImage(userEmail, _selectedImage!);
    setState(() => _selectedImage = null); // Clear après
    if (response['success']) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Photo de profil ajoutée !')));
      return response['path']?.toString() ?? '';
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response['message'] ?? 'Erreur upload')));
      return null;
    }
  }

  Future<void> _register() async {
    if (_formKey.currentState!.validate() && _selectedDate != null) {
      setState(() => _isLoading = true);

      final user = UserModel(
        id: '',
        nom: _nomController.text.trim(),
        prenom: _prenomController.text.trim(),
        adresse: _adresseController.text.trim(),
        dateNaissance: _selectedDate!.toIso8601String(),
        email: _emailController.text.trim(),
        type: 'CLIENT',
        phone: '', // Optionnel
        password: _passwordController.text.trim(),
      );

      print('Debug client register: User = $user');

      final response = await ApiService.register(user);

      setState(() => _isLoading = false);

      if (response['success']) {
        // ✅ Upload photo après succès inscription
        final uploadedPath = await _uploadImage(user.email);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Compte créé ! Bienvenue ${user.prenom}')),
          );
          // Build user from backend response and attach uploaded path if available
          UserModel created = UserModel.fromJson(response['user']);
          if (uploadedPath != null && uploadedPath.isNotEmpty) {
            created = UserModel(
              id: created.id,
              nom: created.nom,
              prenom: created.prenom,
              email: created.email,
              type: created.type,
              dateNaissance: created.dateNaissance,
              adresse: created.adresse,
              phone: created.phone,
              password: created.password,
              category: created.category,
              description: created.description,
              governorate: created.governorate,
              profileImage: uploadedPath,
            );
          }
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => HomeScreen(user: created),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(response['message'] ?? 'Erreur register')),
          );
        }
      }
    } else if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Date de naissance requise')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Inscription Client',
                  style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark)),
              const SizedBox(height: 8),
              const Text('Remplissez vos informations',
                  style: TextStyle(fontSize: 16, color: AppColors.textLight)),
              const SizedBox(height: 30),

              // ✅ Nouveau : Champ photo optionnel
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 100,
                  decoration: BoxDecoration(
                    border:
                        Border.all(color: AppColors.primary.withOpacity(0.3)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Padding(
                        padding: EdgeInsets.all(20),
                        child: Icon(Icons.add_a_photo,
                            color: AppColors.primary, size: 30),
                      ),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Ajouter photo de profil',
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text(
                                'Optionnel – Cliquez pour choisir depuis la galerie',
                                style: TextStyle(
                                    color: AppColors.textLight, fontSize: 14)),
                          ],
                        ),
                      ),
                      if (_selectedImage != null)
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Icon(Icons.check_circle,
                              color: AppColors.success, size: 20),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Nom
              TextFormField(
                controller: _nomController,
                decoration: InputDecoration(
                  labelText: 'Nom',
                  prefixIcon: const Icon(Icons.person_outline),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Nom requis' : null,
              ),
              const SizedBox(height: 20),

              // Prénom
              TextFormField(
                controller: _prenomController,
                decoration: InputDecoration(
                  labelText: 'Prénom',
                  prefixIcon: const Icon(Icons.person_outline),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Prénom requis' : null,
              ),
              const SizedBox(height: 20),

              // Adresse
              TextFormField(
                controller: _adresseController,
                decoration: InputDecoration(
                  labelText: 'Adresse',
                  prefixIcon: const Icon(Icons.location_on_outlined),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Adresse requise' : null,
              ),
              const SizedBox(height: 20),

              // Date de naissance
              GestureDetector(
                onTap: _selectDate,
                child: AbsorbPointer(
                  child: TextFormField(
                    readOnly: true,
                    decoration: InputDecoration(
                      labelText: 'Date de naissance',
                      prefixIcon: const Icon(Icons.cake_outlined),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                      hintText: _selectedDate == null
                          ? 'Sélectionnez une date'
                          : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                    ),
                    validator: (_) =>
                        _selectedDate == null ? 'Date requise' : null,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Email
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Email',
                  prefixIcon: const Icon(Icons.email_outlined),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Email requis';
                  if (!value!.contains('@')) return 'Email invalide';
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Mot de passe
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Mot de passe',
                  prefixIcon: const Icon(Icons.lock_outline),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Mot de passe requis';
                  if (value!.length < 6) return 'Minimum 6 caractères';
                  return null;
                },
              ),
              const SizedBox(height: 30),

              CustomButton(
                  text: 'S\'inscrire',
                  onPressed: _register,
                  isLoading: _isLoading),
            ],
          ),
        ),
      ),
    );
  }
}
