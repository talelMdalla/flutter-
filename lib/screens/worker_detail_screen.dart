import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart'; // Pour appel auto
import '../utils/colors.dart';
import '../models/worker_model.dart';
import '../models/user_model.dart';
import '../models/review_model.dart'; // ✅ Nouveau import pour reviews
import '../services/api_service.dart';
import 'booking_screen.dart'; // Nav pour réservation (assure-toi que le fichier s'appelle booking_screen.dart et classe BookingScreen)
import 'chat_screen.dart'; // Nav pour chat

class WorkerDetailScreen extends StatefulWidget {
  final WorkerModel worker;
  final UserModel? user; // Client user (pour currentUserId)

  const WorkerDetailScreen({Key? key, required this.worker, this.user})
      : super(key: key);

  @override
  State<WorkerDetailScreen> createState() => _WorkerDetailScreenState();
}

class _WorkerDetailScreenState extends State<WorkerDetailScreen> {
  final TextEditingController _commentController = TextEditingController();
  int _selectedStars = 0; // Étoiles sélectionnées (0-5)
  bool _isSubmitting = false;
  List<ReviewModel> _reviews = []; // Liste reviews
  bool _reviewsLoading = true;

  // Appel auto (direct launch)
  Future<void> _callWorker(String phone) async {
    String formattedPhone =
        phone.startsWith('+') ? phone : '+216$phone'; // +216 Tunisie
    final Uri url = Uri.parse('tel:$formattedPhone');
    await launchUrl(url,
        mode: LaunchMode.externalNonBrowserApplication); // Direct launch
  }

  // Mail auto
  Future<void> _emailWorker(String email) async {
    final Uri url = Uri.parse('mailto:$email');
    await launchUrl(url, mode: LaunchMode.externalNonBrowserApplication);
  }

  // Nav vers chat (fix params : currentUserId = user.id, otherProfileImage = worker.profileImage)
  void _sendMessage(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          currentUserId:
              widget.user?.id ?? '19', // ✅ Fix : currentUserId du client
          otherUserId: widget.worker.user.id, // Worker ID
          otherUserName: '${widget.worker.prenom} ${widget.worker.nom}',
          otherProfileImage:
              widget.worker.profileImage ?? '', // ✅ Fix : Photo worker
        ),
      ),
    );
  }

  // Nav vers BookingScreen (fix import/class name)
  void _navigateToBooking() {
    if (widget.user != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BookingScreen(
            // ✅ Fix : BookingScreen (assure import correct)
            worker: widget.worker,
            user: widget.user!,
          ),
        ),
      );
    }
  }

  // ✅ Nouveau : Load reviews au init
  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  Future<void> _loadReviews() async {
    try {
      setState(() => _reviewsLoading = true);
      _reviews = await ApiService.getReviewsByWorker(
          widget.worker.id); // Fetch reviews
      setState(() => _reviewsLoading = false);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur chargement avis: $e')),
      );
      setState(() => _reviewsLoading = false);
    }
  }

  // ✅ Nouveau : Submit review (étoiles + comment)
  Future<void> _submitReview() async {
    if (_selectedStars == 0 || _commentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text('Sélectionnez des étoiles et ajoutez un commentaire.')),
      );
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      await ApiService.addReview(
        widget.worker.id, // Worker ID
        widget.user!.id, // Client ID
        _selectedStars,
        _commentController.text.trim(),
      );
      _commentController.clear();
      _selectedStars = 0; // Reset form
      _loadReviews(); // Refresh liste
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Avis ajouté !')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur envoi avis: $e')),
      );
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.worker.prenom} ${widget.worker.nom}'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar + infos (photo si disponible)
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundImage: widget.worker.profileImage != null &&
                            widget.worker.profileImage!.isNotEmpty
                        ? NetworkImage(
                            ApiService.fileUrl(widget.worker.profileImage))
                        : null,
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: widget.worker.profileImage == null ||
                            widget.worker.profileImage!.isEmpty
                        ? Text(
                            widget.worker.nom.isNotEmpty
                                ? widget.worker.nom[0].toUpperCase()
                                : 'W',
                            style: const TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary),
                          )
                        : null,
                  ),
                  if (widget.worker.isAvailable)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                            color: Colors.green, shape: BoxShape.circle),
                        child: const Icon(Icons.online_prediction,
                            color: Colors.white, size: 16),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                '${widget.worker.prenom} ${widget.worker.nom}',
                style:
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            Center(
              child: Text(
                widget.worker.category,
                style:
                    const TextStyle(fontSize: 16, color: AppColors.textLight),
              ),
            ),
            const SizedBox(height: 20),

            // Étoiles + avis (déjà présent, utilise averageRating/reviewCount)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ...List.generate(
                    5,
                    (index) => Icon(
                          index < widget.worker.averageRating.floor()
                              ? Icons.star
                              : Icons.star_border,
                          color: AppColors.star,
                          size: 24,
                        )),
                const SizedBox(width: 8),
                Text(
                  widget.worker.ratingDisplay, // ✅ Utilise getter du model
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Description
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Description',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(
                      widget.worker.description,
                      style: const TextStyle(fontSize: 14, height: 1.5),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Contact (phone auto)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Contact',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ListTile(
                      leading:
                          const Icon(Icons.phone, color: AppColors.primary),
                      title: Text(widget.worker.phone),
                      onTap: () => _callWorker(
                          widget.worker.phone), // ✅ Clic → Direct app téléphone
                    ),
                    ListTile(
                      leading:
                          const Icon(Icons.email, color: AppColors.primary),
                      title: Text(widget.worker.email),
                      onTap: () => _emailWorker(widget.worker.email),
                    ),
                    ListTile(
                      leading: const Icon(Icons.location_on,
                          color: AppColors.primary),
                      title: Text(widget.worker.governorate),
                      subtitle: Text(widget.worker.location),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),

            // Bouton Créer Réservation (fix nav)
            if (widget.user != null && widget.worker.isAvailable)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed:
                      _navigateToBooking, // ✅ Fix : Call méthode nav (pas direct)
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Créer Réservation',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            if (!widget.worker.isAvailable)
              const SizedBox(
                width: double.infinity,
                child: Card(
                  color: Color(0x1AFFFF98),
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Worker non disponible',
                        style: TextStyle(
                            color: Colors.orange, fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
            const SizedBox(height: 16),

            // Bouton Envoyer Message
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _sendMessage(context), // Nav vers chat
                icon: const Icon(Icons.message_outlined),
                label: const Text('Envoyer Message'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue, // Couleur bleu pour message
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ✅ Nouveau : Formulaire Ajouter Avis (étoiles + commentaire) - Seulement si connecté
            if (widget.user != null) ...[
              const Text(
                'Laisser un Avis',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              // Sélection étoiles (0-5)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                    5,
                    (index) => GestureDetector(
                          onTap: () =>
                              setState(() => _selectedStars = index + 1),
                          child: Icon(
                            index < _selectedStars
                                ? Icons.star
                                : Icons.star_border,
                            color: AppColors.star,
                            size: 32,
                          ),
                        )),
              ),
              const SizedBox(height: 8),
              Text(
                'Note: $_selectedStars / 5',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              // Textarea commentaire
              TextField(
                controller: _commentController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Décrivez votre opinion sur ce worker...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // Bouton Submit
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitReview,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: _isSubmitting
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Envoyer Avis',
                          style: TextStyle(fontSize: 16)),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // ✅ Nouveau : Liste Avis Existants
            const Text(
              'Avis des Clients',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (_reviewsLoading)
              const Center(child: CircularProgressIndicator())
            else if (_reviews.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Aucun avis pour l\'instant'),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _reviews.length,
                itemBuilder: (context, index) {
                  final review = _reviews[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header : Nom client + étoiles + date (flat)
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundImage:
                                    review.clientProfileImage?.isNotEmpty ==
                                            true
                                        ? NetworkImage(ApiService.fileUrl(
                                            review.clientProfileImage))
                                        : null,
                                child: review.clientProfileImage?.isEmpty ==
                                        true
                                    ? Text(
                                        '${review.clientNom[0]}${review.clientPrenom.isNotEmpty ? review.clientPrenom[0] : ''}'
                                            .toUpperCase())
                                    : null,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${review.clientPrenom} ${review.clientNom}', // ✅ Fix : Flat clientNom/prenom
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                    Row(
                                      children: List.generate(
                                        5,
                                        (i) => Icon(
                                          i < review.stars
                                              ? Icons.star
                                              : Icons.star_border,
                                          color: Colors.amber,
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      review.createdAt,
                                      style: const TextStyle(
                                          fontSize: 12, color: Colors.grey),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          // Commentaire
                          Text(review.comment),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
