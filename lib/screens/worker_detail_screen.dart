import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart'; // Pour appel auto
import '../utils/colors.dart';
import '../models/worker_model.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import 'booking_screen.dart'; // Nav pour réservation
import 'chat_screen.dart'; // Nav pour chat

class WorkerDetailScreen extends StatelessWidget {
  final WorkerModel worker;
  final UserModel? user; // Client user (pour currentUserId)

  const WorkerDetailScreen({Key? key, required this.worker, this.user})
      : super(key: key);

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
          currentUserId: user?.id ?? '19', // ✅ Fix : currentUserId du client
          otherUserId: worker.user.id, // Worker ID
          otherUserName: '${worker.prenom} ${worker.nom}',
          otherProfileImage: worker.profileImage ?? '', // ✅ Fix : Photo worker
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${worker.prenom} ${worker.nom}'),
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
                    backgroundImage: worker.profileImage != null &&
                            worker.profileImage!.isNotEmpty
                        ? NetworkImage(ApiService.fileUrl(worker.profileImage))
                        : null,
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: worker.profileImage == null ||
                            worker.profileImage!.isEmpty
                        ? Text(
                            worker.nom.isNotEmpty
                                ? worker.nom[0].toUpperCase()
                                : 'W',
                            style: const TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary),
                          )
                        : null,
                  ),
                  if (worker.isAvailable)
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
                '${worker.prenom} ${worker.nom}',
                style:
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            Center(
              child: Text(
                worker.category,
                style:
                    const TextStyle(fontSize: 16, color: AppColors.textLight),
              ),
            ),
            const SizedBox(height: 20),

            // Étoiles + avis
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ...List.generate(
                    5,
                    (index) => Icon(
                          index < worker.rating.floor()
                              ? Icons.star
                              : Icons.star_border,
                          color: AppColors.star,
                          size: 24,
                        )),
                const SizedBox(width: 8),
                Text(
                  '${worker.rating.toStringAsFixed(1)} (${worker.reviewCount} avis)',
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Prix
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Prix horaire', style: TextStyle(fontSize: 16)),
                    Text(
                      '${worker.pricePerHour.toStringAsFixed(0)} DT/h',
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary),
                    ),
                  ],
                ),
              ),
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
                      worker.description,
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
                      title: Text(worker.phone),
                      onTap: () => _callWorker(
                          worker.phone), // ✅ Clic → Direct app téléphone
                    ),
                    ListTile(
                      leading:
                          const Icon(Icons.email, color: AppColors.primary),
                      title: Text(worker.email),
                      onTap: () => _emailWorker(worker.email),
                    ),
                    ListTile(
                      leading: const Icon(Icons.location_on,
                          color: AppColors.primary),
                      title: Text(worker.governorate),
                      subtitle: Text(worker.location),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),

            // Bouton Créer Réservation
            if (user != null && worker.isAvailable)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          BookingScreen(worker: worker, user: user!),
                    ),
                  ),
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
            if (!worker.isAvailable)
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

            // ✅ Nouveau : Bouton Envoyer Message (comme Facebook)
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
          ],
        ),
      ),
    );
  }
}
