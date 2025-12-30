import 'package:flutter/material.dart';
import '../utils/colors.dart';
import 'client_register_screen.dart';
import 'worker_register_screen.dart';

class RegisterChoiceScreen extends StatelessWidget {
  const RegisterChoiceScreen({Key? key}) : super(key: key);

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
        title: const Text(
          'Créer un compte',
          style:
              TextStyle(color: AppColors.textDark, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          // ✅ Fix : Scroll pour éviter overflow
          padding: const EdgeInsets.all(24),
          child: Column(
            // Ligne 29 : Column maintenant scrollable
            children: [
              const SizedBox(height: 20), // Réduit pour espace
              const Text(
                'Choisissez votre type de compte',
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40), // Espace raisonnable
              // Card Client
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const ClientRegisterScreen()),
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: AppColors.primary, width: 2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.person,
                          size: 64, color: AppColors.primary),
                      const SizedBox(height: 16),
                      const Text('Client',
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark)),
                      const SizedBox(height: 8),
                      const Text('Je cherche des services',
                          style: TextStyle(
                              fontSize: 16, color: AppColors.textLight)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20), // Espace entre cartes
              // Card Travailleur
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const WorkerRegisterScreen()),
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: AppColors.primary, width: 2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.construction,
                          size: 64, color: AppColors.primary),
                      const SizedBox(height: 16),
                      const Text('Travailleur',
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark)),
                      const SizedBox(height: 8),
                      const Text('Je propose des services',
                          style: TextStyle(
                              fontSize: 16, color: AppColors.textLight)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20), // Padding bas
            ],
          ),
        ),
      ),
    );
  }
}
