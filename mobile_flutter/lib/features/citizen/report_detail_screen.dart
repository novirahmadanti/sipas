import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';

class ReportDetailScreen extends StatelessWidget {
  final Map<String, dynamic> report;

  const ReportDetailScreen({super.key, required this.report});

  Widget _buildStepItem(String title, bool isCompleted, bool isCurrent) {
    Color iconBg = Colors.grey.shade300;
    Color iconColor = Colors.grey.shade600;

    if (isCompleted) {
      iconBg = SipasColors.primary;
      iconColor = Colors.white;
    } else if (isCurrent) {
      iconBg = SipasColors.statusPending;
      iconColor = Colors.white;
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
              child: Icon(isCompleted ? Icons.check : Icons.circle, size: 14, color: iconColor),
            ),
            Container(width: 2, height: 28, color: Colors.grey.shade300),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isCurrent || isCompleted ? FontWeight.bold : FontWeight.normal,
                  color: isCurrent ? SipasColors.primary : SipasColors.onBackground,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final int stage = report['stage'] ?? 1;

    return Scaffold(
      backgroundColor: SipasColors.background,
      appBar: AppBar(
        title: Text(report['report_number'], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: SipasColors.primary)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Photo Header
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                report['photo_url'],
                width: double.infinity,
                height: 200,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(height: 200, color: Colors.grey.shade200),
              ),
            ),
            const SizedBox(height: 16),

            // Card Info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: SipasColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: SipasColors.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(report['category_name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: SipasColors.primary)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: SipasColors.primaryFixed, borderRadius: BorderRadius.circular(12)),
                        child: Text(report['status'], style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: SipasColors.onPrimaryFixed)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(report['description'], style: const TextStyle(fontSize: 13, height: 1.4)),
                  const Divider(height: 24),
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 16, color: SipasColors.primary),
                      const SizedBox(width: 6),
                      Expanded(child: Text(report['address_text'], style: const TextStyle(fontSize: 12, color: SipasColors.onSurfaceVariant))),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Stepper Status Tracking
            const Text('Status Penanganan (5 Tahap)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: SipasColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: SipasColors.outlineVariant),
              ),
              child: Column(
                children: [
                  _buildStepItem('1. Menunggu Verifikasi', stage >= 1, stage == 1),
                  _buildStepItem('2. Diterima DLH', stage >= 2, stage == 2),
                  _buildStepItem('3. Ditugaskan ke Petugas', stage >= 3, stage == 3),
                  _buildStepItem('4. Dalam Penanganan Lapangan', stage >= 4, stage == 4),
                  _buildStepItem('5. Selesai Tuntas (Diangkut ke TPA)', stage >= 5, stage == 5),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
