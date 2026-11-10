import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';
import 'task_detail_screen.dart';

class OfficerHomeScreen extends StatefulWidget {
  const OfficerHomeScreen({super.key});

  @override
  State<OfficerHomeScreen> createState() => _OfficerHomeScreenState();
}

class _OfficerHomeScreenState extends State<OfficerHomeScreen> {
  final List<Map<String, dynamic>> _tasks = [
    {
      'id': 1,
      'report_number': 'SWM-2026-0002',
      'category_name': 'Sampah Anorganik',
      'region_name': 'Kedaton',
      'address_text': 'Jl. ZA Pagar Alam No. 9-11, Kedaton (Dekat UTI)',
      'description': 'Limbah plastik botol kemasan menumpuk di saluran air.',
      'status': 'Dalam Proses',
      'latitude': -5.3789,
      'longitude': 105.2587,
      'photo_url': 'https://images.unsplash.com/photo-1611284446314-60a58ac0deb9?auto=format&fit=crop&w=400&q=80',
    },
    {
      'id': 2,
      'report_number': 'SWM-2026-0003',
      'category_name': 'Puing Bangunan',
      'region_name': 'Sukarame',
      'address_text': 'Jl. Endro Suratmin No. 12, Sukarame',
      'description': 'Puing bekas runtuhan genteng dan kayu sisa renovasi.',
      'status': 'Ditugaskan',
      'latitude': -5.3855,
      'longitude': 105.2921,
      'photo_url': 'https://images.unsplash.com/photo-1595278069441-2cf29f8005a4?auto=format&fit=crop&w=400&q=80',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SipasColors.background,
      appBar: AppBar(
        title: const Text('SIPAS Petugas Kebersihan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: SipasColors.primary)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: SipasColors.error),
            onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Officer Profile Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: SipasColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: SipasColors.outlineVariant),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: SipasColors.secondaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.front_loader, color: SipasColors.secondary, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text('Budi Santoso', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                        Text('Armada: Dump Truck 04', style: TextStyle(fontSize: 12, color: SipasColors.primary, fontWeight: FontWeight.w600)),
                        Text('Kecamatan Way Halim & Kedaton', style: TextStyle(fontSize: 11, color: SipasColors.onSurfaceVariant)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Daftar Penugasan Aktif', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                Text('${_tasks.length} Tugas', style: const TextStyle(fontSize: 12, color: SipasColors.onSurfaceVariant)),
              ],
            ),
            const SizedBox(height: 12),

            // Tasks List
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _tasks.length,
              itemBuilder: (context, index) {
                final task = _tasks[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: SipasColors.outlineVariant),
                  ),
                  elevation: 0,
                  color: SipasColors.surfaceContainerLowest,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(task['report_number'], style: const TextStyle(fontWeight: FontWeight.bold, color: SipasColors.primary, fontSize: 13)),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: task['status'] == 'Dalam Proses' ? SipasColors.primaryFixed : SipasColors.statusAssigned.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(task['status'], style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: task['status'] == 'Dalam Proses' ? SipasColors.onPrimaryFixed : SipasColors.statusAssigned)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(task['description'], style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 4),
                        Text('📍 ${task['address_text']}', style: const TextStyle(fontSize: 11, color: SipasColors.onSurfaceVariant)),
                        const Divider(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () {
                                Navigator.push(context, MaterialPageRoute(builder: (_) => TaskDetailScreen(task: task)));
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: SipasColors.primary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              icon: const Icon(Icons.assignment_turned_in, size: 16),
                              label: const Text('Update Progres & Bukti', style: TextStyle(fontSize: 12)),
                            ),
                          ],
                        ),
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
