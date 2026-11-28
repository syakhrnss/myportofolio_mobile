import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/utils/date_utils.dart';

/// Detail satu experience, untuk menampilkan seluruh field yang dikirim API
class ExperienceDetailScreen extends StatelessWidget {
  const ExperienceDetailScreen({super.key, required this.experience});

  final Experience experience;

  Widget _section(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(value),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final thumbnail = experience.thumbnail ?? '';
    return Scaffold(
      appBar: AppBar(
        title: Text(
          experience.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar hanya tampil jika URL-nya tidak kosong.
            if (thumbnail.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  thumbnail,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => const SizedBox(
                    height: 120,
                    child: Center(child: Text('Gambar tidak bisa dimuat.')),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Text(
              experience.title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _section('Peran', experience.role),
            _section('Kategori', experience.categoryDisplay),
            _section(
              'Periode',
              formatDateRange(experience.startedAt, experience.endedAt),
            ),
            _section(
              'Status',
              experience.isOngoing ? 'Masih berlangsung' : 'Selesai',
            ),
            _section('Top', experience.isFeatured ? 'Ya' : 'Tidak'),
            _section('Urutan tampil', experience.displayOrder.toString()),
            _section('Deskripsi', experience.description),
          ],
        ),
      ),
    );
  }
}