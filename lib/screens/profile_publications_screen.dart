import 'package:flutter/material.dart';
import '../utils/colors.dart';
import '../models/publication_model.dart';
import '../services/api_service.dart';

class ProfilePublicationsScreen extends StatefulWidget {
  final String userId;
  final String userType;

  const ProfilePublicationsScreen({
    Key? key,
    required this.userId,
    required this.userType,
  }) : super(key: key);

  @override
  State<ProfilePublicationsScreen> createState() =>
      _ProfilePublicationsScreenState();
}

class _ProfilePublicationsScreenState extends State<ProfilePublicationsScreen> {
  List<PublicationModel> _publications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPublications();
  }

  Future<void> _loadPublications() async {
    setState(() => _isLoading = true);
    try {
      _publications =
          await ApiService.getPublicationsByType('WORKER'); // Seulement workers
      setState(() => _isLoading = false);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erreur: $e')));
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Publications'),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: _isLoading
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
                          pub.createdAt,
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
