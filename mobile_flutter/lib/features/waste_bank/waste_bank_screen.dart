import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';

class WasteBankScreen extends StatelessWidget {
  const WasteBankScreen({super.key});

  final List<Map<String, dynamic>> _banks = const [
    {
      'name': 'Bank Sampah Sahabat Alam Way Halim',
      'region': 'Way Halim',
      'address': 'Jl. Sultan Agung No. 28, Way Halim Permai',
      'contact': '0812-7311-2233',
      'hours': 'Senin - Sabtu (08.00 - 15.00 WIB)',
      'materials': [
        {'item': 'Botol PET Bening', 'price': 'Rp 4.500 / Kg'},
        {'item': 'Kardus Tebal', 'price': 'Rp 2.500 / Kg'},
        {'item': 'Kaleng Aluminium', 'price': 'Rp 14.000 / Kg'},
      ]
    },
    {
      'name': 'Bank Sampah Hijau Lestari Kedaton',
      'region': 'Kedaton',
      'address': 'Jl. Teuku Umar No. 104, Kedaton',
      'contact': '0813-9944-5566',
      'hours': 'Selasa - Minggu (08.30 - 16.00 WIB)',
      'materials': [
        {'item': 'Gelas Plastik PP', 'price': 'Rp 3.500 / Kg'},
        {'item': 'Minyak Jelantah', 'price': 'Rp 6.500 / Liter'},
      ]
    },
    {
      'name': 'Bank Sampah Berkah Sukarame',
      'region': 'Sukarame',
      'address': 'Jl. Pulau Sebesi No. 50, Sukarame',
      'contact': '0852-6633-8899',
      'hours': 'Senin - Jumat (09.00 - 15.00 WIB)',
      'materials': [
        {'item': 'Kertas Arsip Putih', 'price': 'Rp 3.000 / Kg'},
        {'item': 'Besi Plat Bekas', 'price': 'Rp 5.000 / Kg'},
      ]
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SipasColors.background,
      appBar: AppBar(
        title: const Text('Direktori Bank Sampah & Daur Ulang', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: SipasColors.primary)),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _banks.length,
        itemBuilder: (context, index) {
          final b = _banks[index];
          final materials = b['materials'] as List<dynamic>;

          return Card(
            margin: const EdgeInsets.only(bottom: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: SipasColors.outlineVariant),
            ),
            elevation: 0,
            color: SipasColors.surfaceContainerLowest,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(b['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: SipasColors.primary)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: SipasColors.tertiaryContainer, borderRadius: BorderRadius.circular(8)),
                        child: const Text('Aktif', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('📍 ${b['address']}', style: const TextStyle(fontSize: 12, color: SipasColors.onSurfaceVariant)),
                  Text('🕒 ${b['hours']}', style: const TextStyle(fontSize: 11, color: SipasColors.onSurfaceVariant)),
                  Text('📞 ${b['contact']}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: SipasColors.secondary)),
                  const Divider(height: 18),
                  const Text('Daftar Harga Beli Material Daur Ulang:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: materials.map<Widget>((m) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: SipasColors.surfaceContainerLow, borderRadius: BorderRadius.circular(6)),
                        child: Text('${m['item']}: ${m['price']}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: SipasColors.onBackground)),
                      );
                    }).toList(),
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
