import 'package:flutter/material.dart';
import '../utils/colors.dart';
import '../models/publication_model.dart';
import '../services/api_service.dart';

class PublicationsScreen extends StatefulWidget {
  final String userType; // "CLIENT" ou "WORKER"

  const PublicationsScreen({
    Key? key,
    required this.userType,
  }) : super(key: key);

  @override
  State<PublicationsScreen> createState() => _PublicationsScreenState();
}

class _PublicationsScreenState extends State<PublicationsScreen> {
  List<PublicationModel> _publications = [];
  bool _isLoading = true;
  final TextEditingController _contentController = TextEditingController();
  String _currentUserId = '19'; // Remplace par user.id

  @override
  void initState() {
    super.initState();
    _loadPublications();
  }

  Future<void> _loadPublications() async {
    setState(() => _isLoading = true);
    try {
      _publications = await ApiService.getAllPublications();
      setState(() => _isLoading = false);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erreur: $e')));
      setState(() => _isLoading = false);
    }
  }

  Future<void> _createPublication() async {
    if (_contentController.text.isEmpty) return;
    try {
      await ApiService.createPublication(
          _currentUserId, _contentController.text);
      _contentController.clear();
      _loadPublications(); // Refresh
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erreur création: $e')));
    }
  }

  Future<void> _postuler(String publicationId) async {
    try {
      await ApiService.postuler(_currentUserId, publicationId);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Postulé !')));
      _loadPublications(); // Refresh
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erreur postuler: $e')));
    }
  }

  Future<bool> _hasApplied(String publicationId) async {
    try {
      final data = await ApiService.hasApplied(_currentUserId, publicationId);
      return data['applied'] ?? false;
    } catch (e) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Publications'),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: Column(
        children: [
          if (widget.userType == 'WORKER') // Seulement workers créent
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _contentController,
                      decoration: InputDecoration(
                        hintText: 'Partagez une publication...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      maxLines: 3,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _createPublication,
                    child: const Text('Publier'),
                  ),
                ],
              ),
            ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: _publications.length,
                    itemBuilder: (context, index) {
                      final pub = _publications[index];
                      return Card(
                        margin: const EdgeInsets.all(8),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                pub.content,
                                style: const TextStyle(fontSize: 16),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Par ${pub.authorId} • ${pub.createdAt}',
                                style:
                                    TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                              const SizedBox(height: 8),
                              if (widget.userType ==
                                  'WORKER') // Seulement workers postulent
                                FutureBuilder<bool>(
                                  future: _hasApplied(pub.id),
                                  builder: (context, snapshot) {
                                    final applied = snapshot.data ?? false;
                                    return ElevatedButton(
                                      onPressed: applied
                                          ? null
                                          : () => _postuler(pub.id),
                                      child: Text(
                                          applied ? 'Postulé' : 'Postuler'),
                                    );
                                  },
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
