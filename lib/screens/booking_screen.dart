import 'package:flutter/material.dart';
import '../utils/colors.dart';
import '../models/booking_model.dart';
import '../services/api_service.dart';
import '../models/user_model.dart';
import '../models/worker_model.dart';
import '../widgets/custom_button.dart'; // Si custom_button.dart existe ; sinon, utilise ElevatedButton

class BookingScreen extends StatefulWidget {
  final WorkerModel worker;
  final UserModel user;

  const BookingScreen({Key? key, required this.worker, required this.user})
      : super(key: key);

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  String _location = '';
  bool _isLoading = false;

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  Future<void> _createBooking() async {
    if (_location.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lieu requis')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final double totalPrice = widget.worker.pricePerHour * 2; // 2h par défaut
    final booking = BookingModel(
      id: '',
      workerName: '${widget.worker.prenom} ${widget.worker.nom}',
      category: widget.worker.category,
      service: widget.worker.category,
      date: _selectedDate,
      time: _selectedTime.format(context),
      location: _location,
      price: totalPrice,
      status: 'PENDING', // "en cours"
      clientId: int.parse(widget.user.id),
      workerId: int.parse(widget.worker.id),
    );

    print('Debug booking: JSON = ${booking.toJson()}');

    final response = await ApiService.createBooking(booking);

    setState(() => _isLoading = false);

    if (response['success']) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Réservation créée ! ID: ${response['booking']['id']} - Total: $totalPrice DT')),
        );
        Navigator.pop(context); // Retour Home
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response['message'] ?? 'Erreur booking')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Réserver ${widget.worker.prenom} ${widget.worker.nom}'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${widget.worker.prenom} ${widget.worker.nom}',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(widget.worker.category,
                        style: const TextStyle(
                            fontSize: 14, color: AppColors.textLight)),
                    const SizedBox(height: 8),
                    Text('Prix: ${widget.worker.pricePerHour} DT/h',
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              onChanged: (value) => _location = value,
              decoration: InputDecoration(
                labelText: 'Lieu de la réservation',
                prefixIcon: const Icon(Icons.location_on),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              validator: (value) =>
                  value?.isEmpty ?? true ? 'Lieu requis' : null,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: _selectDate,
                    child: AbsorbPointer(
                      child: TextFormField(
                        readOnly: true,
                        decoration: InputDecoration(
                          labelText: 'Date',
                          prefixIcon: const Icon(Icons.calendar_today),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                          hintText:
                              '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: _selectTime,
                    child: AbsorbPointer(
                      child: TextFormField(
                        readOnly: true,
                        decoration: InputDecoration(
                          labelText: 'Heure',
                          prefixIcon: const Icon(Icons.access_time),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)),
                          hintText: _selectedTime.format(context),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : CustomButton(
                      text: 'Confirmer Réservation',
                      onPressed: _createBooking,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
