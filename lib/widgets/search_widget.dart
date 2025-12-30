import 'package:flutter/material.dart';
import '../../utils/constants.dart'; // ✅ Fix : Import pour AppConstants.categories/governorates (pas rouge)

class SearchWidget extends StatefulWidget {
  final Function(String, String) onSearch;

  const SearchWidget({Key? key, required this.onSearch}) : super(key: key);

  @override
  State<SearchWidget> createState() => _SearchWidgetState();
}

class _SearchWidgetState extends State<SearchWidget> {
  String _selectedCategory = 'Plomberie';
  String _selectedGovernorate = 'Tunis';

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 10)
        ],
      ),
      child: Column(
        children: [
          // Dropdown Catégorie
          DropdownButtonFormField<String>(
            value: _selectedCategory,
            decoration: const InputDecoration(
              labelText: 'Catégorie',
              prefixIcon: Icon(Icons.work),
              border: OutlineInputBorder(),
            ),
            items:
                AppConstants.categories // ✅ Pas rouge maintenant (import fixe)
                    .map((c) => DropdownMenuItem<String>(
                          value: c['name'],
                          child: Text(c['name']),
                        ))
                    .toList(),
            onChanged: (value) => setState(() => _selectedCategory = value!),
          ),
          const SizedBox(height: 10),
          // Dropdown Gouvernorat
          DropdownButtonFormField<String>(
            value: _selectedGovernorate,
            decoration: const InputDecoration(
              labelText: 'Gouvernorat',
              prefixIcon: Icon(Icons.map),
              border: OutlineInputBorder(),
            ),
            items: AppConstants.governorates // ✅ Pas rouge (import fixe)
                .map((g) => DropdownMenuItem<String>(
                      value: g,
                      child: Text(g),
                    ))
                .toList(),
            onChanged: (value) => setState(() => _selectedGovernorate = value!),
          ),
          const SizedBox(height: 10),
          // Bouton Rechercher
          ElevatedButton(
            onPressed: () =>
                widget.onSearch(_selectedCategory, _selectedGovernorate),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
            ),
            child: const Text('Rechercher'),
          ),
        ],
      ),
    );
  }
}
