import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/utils/date_utils.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/delete_confirmation.dart';
import 'package:provider/provider.dart';

/// Detail satu experience. Menampilkan seluruh field yang dikirim API.
/// Tombol hapus di bagian bawah butuh login (token) dan hanya berhasil
/// untuk owner.
class ExperienceDetailScreen extends StatelessWidget {
  const ExperienceDetailScreen({super.key, required this.experience});

  final Experience experience;

  Future<void> _delete(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final auth = context.read<AuthState>();
    final api = context.read<ApiClient>();

    // Route guard: belum login -> diarahkan ke LoginScreen.
    final loggedIn = await ensureLoggedIn(context);
    if (!loggedIn || !context.mounted) return;

    final confirmed = await showDeleteConfirmation(
      context,
      title: experience.title,
    );
    if (!confirmed) return;

    final token = auth.token;
    final id = experience.id;
    if (token == null || id == null) return;

    void showMessage(String text) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(text)));
    }

    try {
      await api.deleteExperience(id, token: token);
      showMessage('Experience berhasil dihapus.');
      // true memberi tahu layar daftar untuk memuat ulang datanya.
      navigator.pop(true);
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        await auth.logout();
        showMessage('Sesi login tidak valid. Silakan login ulang.');
      } else if (e.statusCode == 403) {
        showMessage('Akun ini tidak punya izin menghapus experience (403).');
      } else if (e.statusCode == 404) {
        showMessage('Experience tidak ditemukan (mungkin sudah dihapus).');
      } else {
        showMessage('Gagal menghapus experience (kode ${e.statusCode}).');
      }
    } on Exception {
      showMessage('Tidak bisa terhubung ke server. Pastikan Django berjalan.');
    }
  }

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
            _section('Unggulan', experience.isFeatured ? 'Ya' : 'Tidak'),
            _section('Urutan tampil', experience.displayOrder.toString()),
            _section('Deskripsi', experience.description),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _delete(context),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Hapus'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
