import 'package:flutter/material.dart';
import '../utils/colors.dart';
import '../models/worker_model.dart';
import '../widgets/worker_card.dart';
import '../services/api_service.dart';
import 'worker_detail_screen.dart';

class WorkerListScreen extends StatefulWidget {
  final String category;

  const WorkerListScreen({
    Key? key,
    required this.category,
  }) : super(key: key);

  @override
  State<WorkerListScreen> createState() => _WorkerListScreenState();
}

class _WorkerListScreenState extends State<WorkerListScreen> {
  String _sortBy = 'rating';
  bool _showOnlyAvailable = false;
  String _selectedGovernorate =
      'Tous'; // ✅ Fix : Sélection gouvernorat pour recherche
  List<WorkerModel> _workers = [];
  bool _isLoading = true;
  String _error = '';

  // Liste gouvernorats (ex. Tunisie)
  final List<String> _governorates = [
    'Tous',
    'Tunis',
    'Ariana',
    'Ben Arous',
    'Manouba',
    'Sfax',
    'Sousse'
  ];

  @override
  void initState() {
    super.initState();
    _loadWorkers(); // Charge par catégorie initial
  }

  Future<void> _loadWorkers() async {
    setState(() => _isLoading = true);
    try {
      // ✅ Fix : Utilise searchWorkers si gouvernorat sélectionné, sinon getWorkersByCategory
      if (_selectedGovernorate == 'Tous') {
        _workers = await ApiService.getWorkersByCategory(widget.category);
      } else {
        _workers = await ApiService.searchWorkers(
            widget.category, _selectedGovernorate);
      }
      setState(() => _isLoading = false);
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = e.toString();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur chargement: $e')),
      );
    }
  }

  List<WorkerModel> get _filteredWorkers {
    var workers = _workers.where((w) => w.category == widget.category).toList();

    if (_showOnlyAvailable) {
      workers = workers.where((w) => w.isAvailable).toList();
    }

    switch (_sortBy) {
      case 'rating':
        workers.sort((a, b) => b.averageRating.compareTo(
            a.averageRating)); // ✅ Fix : averageRating au lieu de rating
        break;
      case 'price':
        workers.sort((a, b) => a.pricePerHour.compareTo(b.pricePerHour));
        break;
      case 'reviews':
        workers.sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
        break;
    }

    return workers;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.category,
          style: const TextStyle(
            color: AppColors.textDark,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          // ✅ Fix : Bouton rechercher déclenche dialog sélection gouvernorat
          IconButton(
            icon: const Icon(Icons.search, color: AppColors.textDark),
            onPressed: () => _showSearchDialog(), // Recherche
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // ✅ Fix : Dropdown gouvernorat pour recherche
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedGovernorate,
                        decoration: InputDecoration(
                          labelText: 'Gouvernorat',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        items: _governorates
                            .map((g) => DropdownMenuItem(
                                  value: g,
                                  child: Text(g),
                                ))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _selectedGovernorate = value);
                            _loadWorkers(); // Reload avec nouveau gouvernorat
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _loadWorkers, // ✅ Bouton "Rechercher" recharge
                      child: const Text('Rechercher'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: PopupMenuButton<String>(
                        initialValue: _sortBy,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _getSortLabel(),
                                style: const TextStyle(fontSize: 14),
                              ),
                              const Icon(Icons.arrow_drop_down, size: 20),
                            ],
                          ),
                        ),
                        onSelected: (value) {
                          setState(() => _sortBy = value);
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                              value: 'rating', child: Text('Meilleure note')),
                          const PopupMenuItem(
                              value: 'price', child: Text('Prix croissant')),
                          const PopupMenuItem(
                              value: 'reviews', child: Text('Plus d\'avis')),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilterChip(
                      label: const Text('Disponible'),
                      selected: _showOnlyAvailable,
                      onSelected: (value) {
                        setState(() => _showOnlyAvailable = value);
                      },
                      selectedColor: AppColors.primary.withOpacity(0.2),
                      checkmarkColor: AppColors.primary,
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_isLoading)
            const Expanded(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error.isNotEmpty)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, size: 64, color: AppColors.error),
                    const SizedBox(height: 16),
                    Text(
                      'Erreur: $_error',
                      style: const TextStyle(color: AppColors.textDark),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loadWorkers,
                      child: const Text('Réessayer'),
                    ),
                  ],
                ),
              ),
            )
          else if (_filteredWorkers.isEmpty)
            _buildEmptyState()
          else
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _filteredWorkers.length,
                itemBuilder: (context, index) {
                  return WorkerCard(
                    worker: _filteredWorkers[index],
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => WorkerDetailScreen(
                            worker: _filteredWorkers[index],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  // ✅ Fix : Dialog pour sélection gouvernorat (si bouton search cliqué)
  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rechercher par gouvernorat'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: _selectedGovernorate,
              decoration: const InputDecoration(labelText: 'Gouvernorat'),
              items: _governorates
                  .map((g) => DropdownMenuItem(
                        value: g,
                        child: Text(g),
                      ))
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedGovernorate = value);
                  Navigator.pop(context);
                  _loadWorkers(); // Reload avec sélection
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
        ],
      ),
    );
  }

  String _getSortLabel() {
    switch (_sortBy) {
      case 'rating':
        return 'Meilleure note';
      case 'price':
        return 'Prix croissant';
      case 'reviews':
        return 'Plus d\'avis';
      default:
        return 'Trier par';
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '🔍',
            style: TextStyle(fontSize: 80, color: Colors.grey.shade300),
          ),
          const SizedBox(height: 16),
          const Text(
            'Aucun professionnel trouvé',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Essayez de modifier vos filtres',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textLight,
            ),
          ),
        ],
      ),
    );
  }
}
