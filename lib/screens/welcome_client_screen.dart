import 'package:flutter/material.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';
import '../models/worker_model.dart';
import '../widgets/worker_card.dart';
import '../widgets/custom_button.dart';
import '../services/api_service.dart';
import 'worker_detail_screen.dart';
import '../models/user_model.dart';

class WelcomeScreen extends StatefulWidget {
  final UserModel? user;

  const WelcomeScreen({Key? key, this.user}) : super(key: key);

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  String? _selectedCategory;
  String? _selectedGovernorate = 'Tunis';
  List<WorkerModel> _filteredWorkers = [];
  bool _isLoading = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
  }

  Future<void> _searchWorkers() async {
    if (_selectedCategory == null || _selectedGovernorate == null) return;

    setState(() => _isLoading = true);
    _error = ''; // Reset error
    try {
      _filteredWorkers = await ApiService.searchWorkers(
          _selectedCategory!, _selectedGovernorate!); // Tous DB
      print(
          'Debug welcome: ${_filteredWorkers.length} workers from DB (no fallback)'); // Debug
      setState(() => _isLoading = false);
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = e.toString();
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erreur: $e – Vérifiez DB')));
    }
  }

  String _getIconForCategory(String category) {
    switch (category) {
      case 'Plomberie':
        return '🔧';
      case 'Ménage':
        return '🧹';
      case 'Électricité':
        return '⚡';
      case 'Jardinage':
        return '🌿';
      case 'Réparation':
        return '🔨';
      default:
        return '👤';
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            child: Column(
              children: [
                Text(
                    'Bienvenue ${widget.user?.prenom ?? ''} ${widget.user?.nom ?? ''}!',
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                const Text('Choisissez région et service',
                    style: TextStyle(fontSize: 16)),
              ],
            ),
          ),
          const SizedBox(height: 30),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Région',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _selectedGovernorate,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.map_outlined),
                  ),
                  items: AppConstants.governorates
                      .map((g) =>
                          DropdownMenuItem<String>(value: g, child: Text(g)))
                      .toList(),
                  onChanged: (value) =>
                      setState(() => _selectedGovernorate = value),
                ),
                const SizedBox(height: 20),
                const Text('Service (métier)',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.work_outline),
                  ),
                  items: AppConstants.categories.map((c) {
                    final icon = _getIconForCategory(c['name']);
                    return DropdownMenuItem<String>(
                      value: c['name'],
                      child: Row(
                        children: [
                          Text(icon, style: const TextStyle(fontSize: 20)),
                          const SizedBox(width: 8),
                          Text(c['name']),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) =>
                      setState(() => _selectedCategory = value),
                ),
                const SizedBox(height: 30),
                CustomButton(
                  text: 'Rechercher',
                  onPressed:
                      _selectedCategory != null && _selectedGovernorate != null
                          ? _searchWorkers
                          : () {},
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else if (_error.isNotEmpty)
            Center(
              child: Column(
                children: [
                  const Icon(Icons.error, size: 64, color: AppColors.error),
                  Text('Erreur: $_error'),
                  ElevatedButton(
                      onPressed: _searchWorkers,
                      child: const Text('Réessayer')),
                ],
              ),
            )
          else if (_filteredWorkers.isEmpty)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.search_off,
                      size: 80, color: AppColors.textLight),
                  const SizedBox(height: 16),
                  const Text('Aucun profil trouvé',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text(
                      'Vérifiez les filtres ou ajoutez des workers en DB'),
                  ElevatedButton(
                      onPressed: _searchWorkers,
                      child: const Text('Réessayer')),
                ],
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text('${_filteredWorkers.length} profils disponibles',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _filteredWorkers.length,
                    itemBuilder: (context, index) {
                      final worker = _filteredWorkers[index];
                      return WorkerCard(
                        worker: worker,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  WorkerDetailScreen(worker: worker)),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
