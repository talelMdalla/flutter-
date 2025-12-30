import 'package:flutter/material.dart';
import '../utils/colors.dart';
import '../models/worker_model.dart';

class WorkerCard extends StatelessWidget {
  final WorkerModel worker;
  final VoidCallback onTap;

  const WorkerCard({
    Key? key,
    required this.worker,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Avatar (photo si disponible, sinon lettre)
              CircleAvatar(
                radius: 30,
                backgroundImage: (worker.profileImage != null &&
                        worker.profileImage!.isNotEmpty)
                    ? NetworkImage(
                        'http://192.168.1.156:8080${worker.profileImage}') // ✅ Photo backend
                    : null,
                backgroundColor: AppColors.primary.withOpacity(0.1),
                child: (worker.profileImage == null ||
                        worker.profileImage!.isEmpty)
                    ? Text(
                        worker.nom.isNotEmpty
                            ? worker.nom[0].toUpperCase()
                            : 'W',
                        style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${worker.prenom} ${worker.nom}',
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                        if (worker.isAvailable)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text('Disponible',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold)),
                          ),
                      ],
                    ),
                    Text(
                      worker.category,
                      style:
                          TextStyle(fontSize: 14, color: AppColors.textLight),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        ...List.generate(
                            5,
                            (index) => Icon(
                                  index < worker.rating.floor()
                                      ? Icons.star
                                      : Icons.star_border,
                                  color: AppColors.star,
                                  size: 16,
                                )),
                        const SizedBox(width: 4),
                        Text(
                          '${worker.rating.toStringAsFixed(1)} (${worker.reviewCount} avis)',
                          style: TextStyle(
                              fontSize: 12, color: AppColors.textLight),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${worker.pricePerHour.toStringAsFixed(0)} DT/h',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
