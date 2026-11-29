import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/project.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/delete_confirmation.dart';
import 'package:provider/provider.dart';

/// Detail satu proyek. Gambar hanya tampil jika URL gambarnya tidak kosong.
/// Tombol hapus di bagian bawah butuh login (token) dan hanya berhasil
/// untuk owner.
class ProjectDetailScreen extends StatelessWidget {
  const ProjectDetailScreen({super.key, required this.project});

  final Project project;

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
      title: project.title,
    );
    if (!confirmed) return;

    final token = auth.token;
    final id = project.id;
    if (token == null || id == null) return;

    void showMessage(String text) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(text)));
    }

    try {
      await api.deleteProject(id, token: token);
      showMessage('Proyek berhasil dihapus.');
      // true memberi tahu layar daftar untuk memuat ulang datanya.
      navigator.pop(true);
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        await auth.logout();
        showMessage('Sesi login tidak valid. Silakan login ulang.');
      } else if (e.statusCode == 403) {
        showMessage('Akun ini tidak punya izin menghapus proyek (403).');
      } else if (e.statusCode == 404) {
        showMessage('Proyek tidak ditemukan (mungkin sudah dihapus).');
      } else {
        showMessage('Gagal menghapus proyek (kode ${e.statusCode}).');
      }
    } on Exception {
      showMessage('Tidak bisa terhubung ke server. Pastikan Django berjalan.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          project.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (project.image.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  project.image,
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
              project.title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              project.subtitle,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            const Text(
              'Deskripsi',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(project.description),
            const SizedBox(height: 32),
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