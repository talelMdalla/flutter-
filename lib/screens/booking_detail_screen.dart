import 'package:flutter/material.dart';
import '../utils/colors.dart';
import '../models/booking_model.dart';
import '../models/user_model.dart'; // Import pour user type
import '../services/api_service.dart';

class BookingDetailScreen extends StatefulWidget {
  final BookingModel booking;
  final UserModel user; // Required pour type

  const BookingDetailScreen({
    Key? key,
    required this.booking,
    required this.user, // Passé depuis ReservationsScreen
  }) : super(key: key);

  @override
  State<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends State<BookingDetailScreen> {
  Future<void> _acceptBooking() async {
    try {
      await ApiService.acceptBooking(widget.booking.id); // PUT /accept
      Navigator.pop(context); // Retour
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Réservation acceptée')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  Future<void> _rejectBooking() async {
    try {
      await ApiService.rejectBooking(widget.booking.id); // PUT /reject
      Navigator.pop(context); // Retour
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Réservation refusée')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWorker = widget.user.type == 'WORKER';
    final isPending = widget.booking.status.toLowerCase() == 'pending';
    return Scaffold(
      appBar: AppBar(
        title: Text(isWorker && isPending
            ? 'Nouvelle Réservation'
            : 'Détails Réservation'),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Photo
            Center(
              child: Image.asset(
                'assets/images/version2.jpg',
                width: 200,
                height: 150,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 16),
            // Infos
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isWorker) ...[
                      // Infos client pour worker
                      Text(
                        'Client: ${widget.booking.clientPrenom} ${widget.booking.clientNom}',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                    ],
                    Text('Service: ${widget.booking.service}',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('Catégorie: ${widget.booking.category}'),
                    Text('Prix: ${widget.booking.price} DT'),
                    Text('Date: ${widget.booking.date}'),
                    Text('Heure: ${widget.booking.time}'),
                    Text('Adresse: ${widget.booking.location}'),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: widget.booking.statusColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        widget.booking.statusDisplay,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 14),
                      ),
                    ),
                    if (isWorker && isPending) ...[
                      // Boutons pour worker pending
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton.icon(
                            onPressed: _acceptBooking,
                            icon: const Icon(Icons.check, color: Colors.white),
                            label: const Text('Accepter'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: _rejectBooking,
                            icon: const Icon(Icons.close, color: Colors.white),
                            label: const Text('Refuser'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
