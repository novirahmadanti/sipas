import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  final List<Map<String, String>> _schedules = const [
    {
      'region': 'Way Halim',
      'shift': 'Pagi (06:00 - 09:30 WIB)',
      'route': 'Jl. Sultan Agung -> Jl. Ki Maja -> Pasar Way Halim',
      'fleet': 'Dump Truck 04',
    },
    {
      'region': 'Kedaton',
      'shift': 'Pagi (06:30 - 10:00 WIB)',
      'route': 'Jl. ZA Pagar Alam -> Kampus UTI -> TPS Kedaton',
      'fleet': 'Armroll Truck 02',
    },
    {
      'region': 'Sukarame',
      'shift': 'Siang (13:00 - 16:30 WIB)',
      'route': 'Jl. Ryacudu -> Korpri Raya -> Sukarame Baru',
      'fleet': 'Dump Truck 06',
    },
    {
      'region': 'Tanjung Karang Pusat',
      'shift': 'Malam (20:00 - 23:30 WIB)',
      'route': 'Kawasan Pertokoan Kartini & Pasar Bambu Kuning',
      'fleet': 'Armroll Truck 01',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SipasColors.background,
      appBar: AppBar(
        title: const Text('Jadwal Pengangkutan Sampah', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: SipasColors.primary)),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _schedules.length,
        itemBuilder: (context, index) {
          final s = _schedules[index];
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
                      Text(s['region']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: SipasColors.onBackground)),
                      Text(s['shift']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: SipasColors.primary, fontFamily: 'monospace')),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('Rute: ${s['route']}', style: const TextStyle(fontSize: 12, color: SipasColors.onSurfaceVariant)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.local_shipping, size: 14, color: SipasColors.secondary),
                      const SizedBox(width: 4),
                      Text('Armada: ${s['fleet']}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: SipasColors.secondary)),
                    ],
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
