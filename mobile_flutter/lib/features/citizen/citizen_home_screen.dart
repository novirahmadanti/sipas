import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';
import 'report_form_screen.dart';
import 'report_detail_screen.dart';
import '../schedule/schedule_screen.dart';
import '../waste_bank/waste_bank_screen.dart';

class CitizenHomeScreen extends StatefulWidget {
  const CitizenHomeScreen({super.key});

  @override
  State<CitizenHomeScreen> createState() => _CitizenHomeScreenState();
}

class _CitizenHomeScreenState extends State<CitizenHomeScreen> {
  int _currentIndex = 0;

  final List<Map<String, dynamic>> _mockReports = [
    {
      'id': 1,
      'report_number': 'SWM-2026-0001',
      'region_name': 'Way Halim',
      'category_name': 'Sampah Organik',
      'description': 'Tumpukan sampah pasar meluber ke badan jalan dekat halte Way Halim.',
      'address_text': 'Jl. Ki Maja No. 45, Way Halim',
      'status': 'Selesai',
      'photo_url': 'https://images.unsplash.com/photo-1532996122724-e3c354a0b15b?auto=format&fit=crop&w=400&q=80',
      'stage': 5,
      'created_at': '8 Nov 2026, 08:30 WIB',
    },
    {
      'id': 2,
      'report_number': 'SWM-2026-0002',
      'region_name': 'Kedaton',
      'category_name': 'Sampah Anorganik',
      'description': 'Limbah plastik botol kemasan menumpuk di saluran air dekat kampus UTI.',
      'address_text': 'Jl. ZA Pagar Alam No. 9-11, Kedaton',
      'status': 'Dalam Proses',
      'photo_url': 'https://images.unsplash.com/photo-1611284446314-60a58ac0deb9?auto=format&fit=crop&w=400&q=80',
      'stage': 4,
      'created_at': '9 Nov 2026, 10:15 WIB',
    },
  ];

  Widget _buildStatusChip(String status) {
    Color bg = SipasColors.statusPending.withValues(alpha: 0.15);
    Color fg = SipasColors.statusPending;

    if (status == 'Selesai') {
      bg = SipasColors.statusCompleted.withValues(alpha: 0.15);
      fg = SipasColors.statusCompleted;
    } else if (status == 'Dalam Proses') {
      bg = SipasColors.primaryFixed;
      fg = SipasColors.onPrimaryFixed;
    } else if (status == 'Ditugaskan' || status == 'Diterima') {
      bg = SipasColors.statusAssigned.withValues(alpha: 0.15);
      fg = SipasColors.statusAssigned;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(status, style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_currentIndex == 1) return const ScheduleScreen();
    if (_currentIndex == 2) return const WasteBankScreen();

    return Scaffold(
      backgroundColor: SipasColors.background,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                color: SipasColors.surfaceContainerLow,
              ),
              child: Image.asset('assets/logo-pemkot.png', fit: BoxFit.contain),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('SIPAS Mobile', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: SipasColors.primary)),
                Text('Kota Bandar Lampung', style: TextStyle(fontSize: 10, color: SipasColors.onSurfaceVariant)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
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
            // Welcome Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [SipasColors.primary, SipasColors.primaryContainer],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Selamat Datang, Andi Pratama', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  const Text('Lihat tumpukan sampah liar di sekitar Anda? Ambil foto dan laporkan sekarang!', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportFormScreen()));
                    },
                    icon: const Icon(Icons.add_a_photo, size: 18),
                    label: const Text('Buat Pengaduan'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: SipasColors.primary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('Riwayat Pengaduan Anda', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: SipasColors.onBackground)),
                Text('2 Laporan', style: TextStyle(fontSize: 12, color: SipasColors.onSurfaceVariant)),
              ],
            ),
            const SizedBox(height: 12),

            // Report List
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _mockReports.length,
              itemBuilder: (context, index) {
                final r = _mockReports[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: SipasColors.outlineVariant),
                  ),
                  elevation: 0,
                  color: SipasColors.surfaceContainerLowest,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => ReportDetailScreen(report: r)));
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(r['report_number'], style: const TextStyle(fontWeight: FontWeight.bold, color: SipasColors.primary, fontSize: 13)),
                              _buildStatusChip(r['status']),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(r['photo_url'], width: 64, height: 64, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(width: 64, height: 64, color: Colors.grey)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(r['description'], maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                                    const SizedBox(height: 4),
                                    Text('📍 ${r['address_text']}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: SipasColors.onSurfaceVariant)),
                                    const SizedBox(height: 4),
                                    Text(r['created_at'], style: const TextStyle(fontSize: 10, color: Colors.grey)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 20),
            // Footer Info
            const Center(
              child: Text(
                'Copyright©2026 by Nama Novi Rahmadanti dan Dr. Erliyan Redy Susanto, M.Kom',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10, color: SipasColors.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.calendar_today_outlined), selectedIcon: Icon(Icons.calendar_today), label: 'Jadwal'),
          NavigationDestination(icon: Icon(Icons.recycling_outlined), selectedIcon: Icon(Icons.recycling), label: 'Bank Sampah'),
        ],
      ),
    );
  }
}
