import 'package:flutter/material.dart';
import '../utils/colors.dart';
import '../models/publication_model.dart';
import '../models/comment_model.dart'; // ✅ Nouveau import pour commentaires
import '../services/api_service.dart';

class PublicationDetailScreen extends StatefulWidget {
  final PublicationModel publication;
  final String userId; // Reçoit userId pour comment

  const PublicationDetailScreen(
      {Key? key, required this.publication, required this.userId})
      : super(key: key);

  @override
  State<PublicationDetailScreen> createState() =>
      _PublicationDetailScreenState();
}

class _PublicationDetailScreenState extends State<PublicationDetailScreen> {
  final TextEditingController _commentController = TextEditingController();
  bool _isLoading = false;
  List<CommentModel> _comments = []; // ✅ Nouveau : Liste commentaires
  bool _commentsLoading = true; // ✅ Nouveau : Loading commentaires

  @override
  void initState() {
    super.initState();
    _loadComments(); // ✅ Nouveau : Fetch commentaires au load
  }

  Future<void> _loadComments() async {
    try {
      setState(() => _commentsLoading = true);
      _comments = await ApiService.getComments(
          widget.publication.id); // ✅ Nouveau : Fetch liste
      setState(() => _commentsLoading = false);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur chargement commentaires: $e')),
      );
      setState(() => _commentsLoading = false);
    }
  }

  Future<void> _addComment() async {
    if (_commentController.text.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      await ApiService.addComment(
        widget.publication.id,
        widget.userId, // Utilise userId réel
        _commentController.text,
      );
      _commentController.clear();
      _loadComments(); // ✅ Nouveau : Refresh liste après add
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur commentaire: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Fix : Safe initials pour empty strings (RangeError)
    String initials = '';
    if (widget.publication.authorPrenom.isNotEmpty) {
      initials += widget.publication.authorPrenom[0].toUpperCase();
    }
    if (widget.publication.authorNom.isNotEmpty) {
      initials += widget.publication.authorNom[0].toUpperCase();
    }
    if (initials.isEmpty) {
      initials = 'U'; // Défaut si vide
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Publication'),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                CircleAvatar(
                  backgroundImage:
                      widget.publication.authorProfileImage.isNotEmpty
                          ? NetworkImage(ApiService.fileUrl(
                              widget.publication.authorProfileImage))
                          : null,
                  child: widget.publication.authorProfileImage.isNotEmpty
                      ? null
                      : Text(initials),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${widget.publication.authorPrenom} ${widget.publication.authorNom}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(widget.publication.createdAt,
                          style: const TextStyle(
                              fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Contenu
            Text(widget.publication.content,
                style: const TextStyle(fontSize: 16)),
            if (widget.publication.imageUrl.isNotEmpty) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  ApiService.fileUrl(widget.publication.imageUrl),
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                ),
              ),
            ],
            const SizedBox(height: 16),
            // Actions
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.thumb_up, color: Colors.blue),
                  onPressed: () => ApiService.likePublication(
                      widget.publication.id, widget.userId), // Utilise userId
                  tooltip: 'Like',
                ),
                Text('${widget.publication.likesCount} likes'),
                const Spacer(),
                Text('${widget.publication.commentsCount} commentaires'),
              ],
            ),
            // ✅ Nouveau : Liste commentaires (comme Facebook)
            if (_commentsLoading)
              const Center(child: CircularProgressIndicator())
            else if (_comments.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('Aucun commentaire pour l\'instant'),
              )
            else
              ListView.builder(
                shrinkWrap: true, // ✅ Fix : Shrink pour SingleChildScrollView
                physics:
                    const NeverScrollableScrollPhysics(), // ✅ Fix : Pas scroll nested
                itemCount: _comments.length,
                itemBuilder: (context, index) {
                  final comment = _comments[index];
                  // ✅ Fix : Safe initials pour commenter
                  String commenterInitials = '';
                  if (comment.user.nom.isNotEmpty)
                    commenterInitials = comment.user.nom[0].toUpperCase();
                  if (commenterInitials.isEmpty) commenterInitials = 'U';
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundImage:
                                    (comment.user.profileImage?.isNotEmpty ??
                                            false)
                                        ? NetworkImage(ApiService.fileUrl(
                                            comment.user.profileImage!))
                                        : null,
                                child: (comment.user.profileImage?.isNotEmpty ??
                                        false)
                                    ? null
                                    : Text(commenterInitials),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${comment.user.prenom} ${comment.user.nom}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                    Text(comment.createdAt,
                                        style: const TextStyle(
                                            fontSize: 12, color: Colors.grey)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(comment.text,
                              style: const TextStyle(fontSize: 16)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            // Input commentaire
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _commentController,
                      decoration: const InputDecoration(
                        hintText: 'Ajouter un commentaire...',
                        border: InputBorder.none,
                      ),
                      onSubmitted: (_) => _addComment(),
                    ),
                  ),
                  IconButton(
                    onPressed: _isLoading ? null : _addComment,
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
