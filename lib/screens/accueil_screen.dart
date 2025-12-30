import 'package:flutter/material.dart';
import '../utils/colors.dart';
import '../models/publication_model.dart';
import '../services/api_service.dart';
import 'publication_detail_screen.dart';
import 'create_publication_screen.dart';

class AccueilScreen extends StatefulWidget {
  final String userType; // CLIENT ou WORKER
  final String userId;

  const AccueilScreen({
    Key? key,
    required this.userType,
    required this.userId,
  }) : super(key: key);

  @override
  State<AccueilScreen> createState() => _AccueilScreenState();
}

class _AccueilScreenState extends State<AccueilScreen> {
  List<PublicationModel> _publications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPublications();
  }

  Future<void> _loadPublications() async {
    try {
      setState(() => _isLoading = true);
      _publications = await ApiService.getAllPublications();
      setState(() => _isLoading = false);
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur chargement: $e')),
      );
    }
  }

  Future<void> _likePublication(String publicationId) async {
    try {
      await ApiService.likePublication(publicationId, widget.userId);
      _loadPublications();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur like: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Accueil'),
        backgroundColor: AppColors.primary,
        elevation: 0,
        actions: widget.userType == 'WORKER'
            ? [
                IconButton(
                  icon: const Icon(Icons.add, color: Colors.white),
                  tooltip: 'Créer publication',
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          CreatePublicationScreen(userId: widget.userId),
                    ),
                  ).then((_) => _loadPublications()),
                ),
              ]
            : null,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _publications.isEmpty
              ? const Center(child: Text('Aucune publication'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _publications.length,
                  itemBuilder: (context, index) {
                    final pub = _publications[index];

                    // ✅ PREMIÈRE LETTRE DU PRÉNOM (si pas de photo)
                    final String avatarLetter = pub.authorPrenom.isNotEmpty
                        ? pub.authorPrenom[0].toUpperCase()
                        : '';

                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // ================= HEADER =================
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 22,
                                  backgroundColor:
                                      AppColors.primary.withOpacity(0.1),
                                  backgroundImage:
                                      pub.authorProfileImage.isNotEmpty
                                          ? NetworkImage(
                                              ApiService.fileUrl(
                                                  pub.authorProfileImage),
                                            )
                                          : null,
                                  child: pub.authorProfileImage.isEmpty
                                      ? (avatarLetter.isNotEmpty
                                          ? Text(
                                              avatarLetter,
                                              style: const TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.primary,
                                              ),
                                            )
                                          : const Icon(
                                              Icons.person,
                                              color: Colors.grey,
                                            ))
                                      : null,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${pub.authorPrenom} ${pub.authorNom}'
                                                .trim()
                                                .isNotEmpty
                                            ? '${pub.authorPrenom} ${pub.authorNom}'
                                                .trim()
                                            : 'Utilisateur',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold),
                                      ),
                                      Text(
                                        pub.createdAt,
                                        style: const TextStyle(
                                            fontSize: 12, color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 10),

                            // ================= CONTENU =================
                            Text(
                              pub.content,
                              style: const TextStyle(fontSize: 16),
                            ),

                            if (pub.imageUrl.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  ApiService.fileUrl(pub.imageUrl),
                                  width: double.infinity,
                                  height: 200,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(Icons.error, size: 40),
                                ),
                              ),
                            ],

                            const SizedBox(height: 10),

                            // ================= ACTIONS =================
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.thumb_up,
                                          color: Colors.blue),
                                      onPressed: () => _likePublication(pub.id),
                                    ),
                                    Text('${pub.likesCount}'),
                                  ],
                                ),
                                GestureDetector(
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => PublicationDetailScreen(
                                        publication: pub,
                                        userId: widget.userId,
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.comment,
                                          color: Colors.grey),
                                      const SizedBox(width: 4),
                                      Text('${pub.commentsCount}'),
                                    ],
                                  ),
                                ),
                              ],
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
