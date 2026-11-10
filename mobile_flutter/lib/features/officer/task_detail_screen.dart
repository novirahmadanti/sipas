import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';

class TaskDetailScreen extends StatefulWidget {
  final Map<String, dynamic> task;

  const TaskDetailScreen({super.key, required this.task});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  String _selectedStatus = 'Selesai';
  final _volumeController = TextEditingController(text: '1.8 m³ (1.1 Ton)');
  final _notesController = TextEditingController();
  bool _photoAfterAttached = true;
  bool _isSaving = false;

  void _saveStatus() async {
    if (_selectedStatus == 'Selesai' && !_photoAfterAttached) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Foto bukti sesudah pembersihan wajib diunggah!'), backgroundColor: SipasColors.error),
      );
      return;
    }

    setState(() => _isSaving = true);
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() => _isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Tugas ${widget.task['report_number']} berhasil diperbarui menjadi $_selectedStatus!'), backgroundColor: SipasColors.statusCompleted),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SipasColors.background,
      appBar: AppBar(
        title: Text(widget.task['report_number'], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: SipasColors.primary)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Task info card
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
                  Text(widget.task['description'], style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text('📍 ${widget.task['address_text']}', style: const TextStyle(fontSize: 12, color: SipasColors.onSurfaceVariant)),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Status dropdown
            const Text('Status Pekerjaan', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: _selectedStatus,
              decoration: InputDecoration(
                filled: true,
                fillColor: SipasColors.surfaceContainerLowest,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: SipasColors.outlineVariant)),
              ),
              items: const [
                DropdownMenuItem(value: 'Dalam Proses', child: Text('Dalam Proses (Sedang Ditangani)')),
                DropdownMenuItem(value: 'Selesai', child: Text('Selesai (Tuntas Diangkut)')),
              ],
              onChanged: (val) => setState(() => _selectedStatus = val ?? 'Selesai'),
            ),
            const SizedBox(height: 16),

            // Volume collected
            const Text('Volume / Berat Sampah Terangkut', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            TextField(
              controller: _volumeController,
              decoration: InputDecoration(
                filled: true,
                fillColor: SipasColors.surfaceContainerLowest,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: SipasColors.outlineVariant)),
              ),
            ),
            const SizedBox(height: 16),

            // Photos Before and After (FR-06)
            const Text('Bukti Foto Lapangan (Before & After)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Foto Sebelum (Aduan)', style: TextStyle(fontSize: 11, color: SipasColors.onSurfaceVariant)),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(widget.task['photo_url'], height: 110, width: double.infinity, fit: BoxFit.cover),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Foto Sesudah (After) *', style: TextStyle(fontSize: 11, color: SipasColors.primary, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      InkWell(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Foto kamera bukti bersih terlampir!'), duration: Duration(seconds: 1)));
                        },
                        child: Container(
                          height: 110,
                          decoration: BoxDecoration(
                            color: SipasColors.primaryFixed.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: SipasColors.primary),
                          ),
                          child: const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.check_circle, color: SipasColors.primary, size: 28),
                                SizedBox(height: 4),
                                Text('Foto Terlampir', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: SipasColors.primary)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Notes
            const Text('Catatan Petugas Lapangan', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            TextField(
              controller: _notesController,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: 'Contoh: Area telah disiram dan disterilkan...',
                filled: true,
                fillColor: SipasColors.surfaceContainerLowest,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: SipasColors.outlineVariant)),
              ),
            ),
            const SizedBox(height: 24),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveStatus,
                style: ElevatedButton.styleFrom(
                  backgroundColor: SipasColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: _isSaving
                    ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                    : const Text('Simpan & Selesaikan Tugas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

