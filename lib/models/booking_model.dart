import 'package:flutter/material.dart'; // Pour Color dans statusColor

class BookingModel {
  final String id;
  final String workerName;
  final String category;
  final String service;
  final DateTime date;
  final String time;
  final String location;
  final double price;
  final String status;
  final int clientId;
  final int workerId;
  final String clientPrenom; // Optionnel pour détails worker
  final String clientNom; // Optionnel pour détails worker

  BookingModel({
    required this.id,
    required this.workerName,
    required this.category,
    required this.service,
    required this.date,
    required this.time,
    required this.location,
    required this.price,
    required this.status,
    required this.clientId,
    required this.workerId,
    this.clientPrenom = '', // Optionnel, défaut ''
    this.clientNom = '', // Optionnel, défaut ''
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'workerName': workerName,
        'category': category,
        'service': service,
        'date':
            '${date.toIso8601String().split('T')[0]}T$time:00', // Full LocalDateTime
        'time': time,
        'location': location,
        'price': price,
        'status': 'PENDING', // Uppercase pour backend
        'clientId': clientId,
        'workerId': workerId,
      };

  factory BookingModel.fromJson(Map<String, dynamic> json) => BookingModel(
        id: json['id']?.toString() ?? '',
        workerName: json['workerName'] ?? '',
        category: json['category'] ?? '',
        service: json['service'] ?? '',
        date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
        time: json['time'] ?? '',
        location: json['location'] ?? '',
        price: (json['price'] ?? 0).toDouble(),
        status: json['status'] ?? 'PENDING',
        clientId: json['clientId'] ?? 0,
        workerId: json['workerId'] ?? 0,
        clientPrenom: json['client']?['prenom']?.toString() ??
            '', // Parse nested si présent
        clientNom:
            json['client']?['nom']?.toString() ?? '', // Parse nested si présent
      );

  // Status display (français, "En cours" pour client pending, "Nouvelle réservation" pour worker – logique UI)
  String get statusDisplay {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'En cours'; // Pour client ; worker override en UI
      case 'in_progress':
        return 'En cours';
      case 'acceptee':
        return 'Acceptée'; // ✅ Nouveau
      case 'refusee':
        return 'Refusée'; // ✅ Nouveau
      default:
        return status;
    }
  }

  // Status color pour UI
  Color get statusColor {
    switch (status.toLowerCase()) {
      case 'pending':
      case 'in_progress':
        return Colors.orange; // Jaune/orange pour "En cours" / "Nouvelle"
      case 'acceptee':
        return Colors.green; // Vert pour "Acceptée"
      case 'refusee':
        return Colors.red; // Rouge pour "Refusée"
      default:
        return Colors.grey;
    }
  }
}
