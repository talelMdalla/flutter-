import 'package:flutter/material.dart';
import '../utils/colors.dart';
import '../models/booking_model.dart';
import '../models/user_model.dart'; // Import pour user
import '../services/api_service.dart';
import 'booking_detail_screen.dart'; // Import pour détails

class ReservationsScreen extends StatefulWidget {
  final UserModel user;

  const ReservationsScreen({Key? key, required this.user}) : super(key: key);

  @override
  State<ReservationsScreen> createState() => _ReservationsScreenState();
}

class _ReservationsScreenState extends State<ReservationsScreen> {
  List<BookingModel> _bookings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    try {
      setState(() => _isLoading = true);
      final bookings = widget.user.type == 'CLIENT'
          ? await ApiService.getBookingsByClient(widget.user.email)
          : await ApiService.getBookingsByWorker(widget.user.email);
      setState(() {
        _bookings = bookings;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur chargement: $e')),
      );
    }
  }

  Future<void> _acceptBooking(String bookingId) async {
    try {
      await ApiService.acceptBooking(bookingId); // PUT /accept
      _loadBookings(); // Refresh
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Réservation acceptée')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  Future<void> _rejectBooking(String bookingId) async {
    try {
      await ApiService.rejectBooking(bookingId); // PUT /reject
      _loadBookings(); // Refresh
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
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.user.type == 'CLIENT'
            ? 'Mes Réservations'
            : 'Réservations Clients'),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _bookings.isEmpty
              ? const Center(child: Text('Aucune réservation'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _bookings.length,
                  itemBuilder: (context, index) {
                    final booking = _bookings[index];
                    final isWorker = widget.user.type == 'WORKER';
                    final displayStatus = booking.status.toLowerCase() ==
                                'pending' &&
                            isWorker
                        ? 'Nouvelle réservation' // ✅ Override pour worker pending
                        : booking.statusDisplay; // "En cours" pour client
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: ListTile(
                        leading: Image.asset(
                          'assets/images/version2.jpg', // Photo fixe
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                        ),
                        title: Text(booking.service),
                        subtitle: Text(
                            'Prix: ${booking.price} DT | Date: ${booking.date}'),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: booking.statusColor,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                displayStatus,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 12),
                              ),
                            ),
                            // Clic pour détails (worker/client)
                            GestureDetector(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => BookingDetailScreen(
                                    booking: booking,
                                    user: widget.user, // Pass user pour type
                                  ),
                                ),
                              ),
                              child:
                                  const Icon(Icons.arrow_forward_ios, size: 16),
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
