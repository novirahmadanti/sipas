import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';
import '../../core/services/api_service.dart';

class ReportFormScreen extends StatefulWidget {
  const ReportFormScreen({super.key});

  @override
  State<ReportFormScreen> createState() => _ReportFormScreenState();
}

class _ReportFormScreenState extends State<ReportFormScreen> {
  final _descController = TextEditingController();
  final _addressController = TextEditingController(text: 'Jl. Ki Maja, Way Halim, Kota Bandar Lampung');
  int _selectedCategory = 1;
  int _selectedRegion = 1;
  double _lat = -5.388200;
  double _lng = 105.275800;
  bool _isSubmitting = false;

  void _submit() async {
    if (_descController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Deskripsi sampah wajib diisi'), backgroundColor: SipasColors.error),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(seconds: 1)); // Simulating network

    await ApiService.createReport(
      categoryId: _selectedCategory,
      regionId: _selectedRegion,
      description: _descController.text,
      address: _addressController.text,
      lat: _lat,
      lng: _lng,
      photoUrls: ['https://images.unsplash.com/photo-1532996122724-e3c354a0b15b'],
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: SipasColors.primary),
            SizedBox(width: 8),
            Text('Laporan Terkirim!'),
          ],
        ),
        content: const Text(
          'Nomor Tiket: #SWM-2026-0007\n\nLaporan Anda berhasil disimpan dan langsung masuk antrean verifikasi Dinas Lingkungan Hidup Kota Bandar Lampung.',
          style: TextStyle(fontSize: 13),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: SipasColors.primary, foregroundColor: Colors.white),
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SipasColors.background,
      appBar: AppBar(
        title: const Text('Buat Pengaduan Sampah', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: SipasColors.primary)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category Selection
            const Text('Kategori Sampah', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Organik'),
                  selected: _selectedCategory == 1,
                  onSelected: (val) => setState(() => _selectedCategory = 1),
                  selectedColor: SipasColors.secondaryContainer,
                ),
                ChoiceChip(
                  label: const Text('Anorganik'),
                  selected: _selectedCategory == 2,
                  onSelected: (val) => setState(() => _selectedCategory = 2),
                  selectedColor: SipasColors.secondaryContainer,
                ),
                ChoiceChip(
                  label: const Text('B3 / Medis'),
                  selected: _selectedCategory == 3,
                  onSelected: (val) => setState(() => _selectedCategory = 3),
                  selectedColor: SipasColors.errorContainer,
                ),
                ChoiceChip(
                  label: const Text('Puing'),
                  selected: _selectedCategory == 4,
                  onSelected: (val) => setState(() => _selectedCategory = 4),
                  selectedColor: SipasColors.secondaryContainer,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Region Dropdown
            const Text('Kecamatan', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            DropdownButtonFormField<int>(
              initialValue: _selectedRegion,
              decoration: InputDecoration(
                filled: true,
                fillColor: SipasColors.surfaceContainerLowest,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: SipasColors.outlineVariant)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              items: const [
                DropdownMenuItem(value: 1, child: Text('Way Halim')),
                DropdownMenuItem(value: 2, child: Text('Kedaton')),
                DropdownMenuItem(value: 3, child: Text('Sukarame')),
                DropdownMenuItem(value: 4, child: Text('Tanjung Karang Pusat')),
                DropdownMenuItem(value: 5, child: Text('Teluk Betung Selatan')),
                DropdownMenuItem(value: 6, child: Text('Kemiling')),
                DropdownMenuItem(value: 7, child: Text('Rajabasa')),
                DropdownMenuItem(value: 8, child: Text('Enggal')),
              ],
              onChanged: (val) => setState(() => _selectedRegion = val ?? 1),
            ),
            const SizedBox(height: 16),

            // Description Field
            const Text('Deskripsi Kondisi Sampah', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            TextField(
              controller: _descController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Jelaskan tumpukan sampah, bau, atau hambatan jalan...',
                filled: true,
                fillColor: SipasColors.surfaceContainerLowest,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: SipasColors.outlineVariant)),
              ),
            ),
            const SizedBox(height: 16),

            // Address & GPS
            const Text('Alamat & Lokasi', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            TextField(
              controller: _addressController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.location_on_outlined, size: 20),
                filled: true,
                fillColor: SipasColors.surfaceContainerLowest,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: SipasColors.outlineVariant)),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: SipasColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('GPS: $_lat, $_lng (PostGIS SRID 4326)', style: const TextStyle(fontSize: 11, fontFamily: 'monospace', color: SipasColors.primary)),
                  const Icon(Icons.gps_fixed, size: 16, color: SipasColors.primary),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Photo Upload
            const Text('Foto Bukti Lapangan', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            InkWell(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Foto kamera berhasil diambil!'), duration: Duration(seconds: 1)),
                );
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 24),
                decoration: BoxDecoration(
                  color: SipasColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: SipasColors.outlineVariant, style: BorderStyle.solid),
                ),
                child: Column(
                  children: const [
                    Icon(Icons.camera_alt_outlined, size: 36, color: SipasColors.primary),
                    SizedBox(height: 6),
                    Text('Ambil Foto Kamera / Galeri', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: SipasColors.onBackground)),
                    Text('Format JPG/PNG maks. 5MB', style: TextStyle(fontSize: 10, color: SipasColors.onSurfaceVariant)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: SipasColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: _isSubmitting
                    ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                    : const Text('Kirim Pengaduan Sekarang', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

