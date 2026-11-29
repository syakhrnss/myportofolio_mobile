import 'package:material_ui/material_ui.dart';

/// Menampilkan dialog konfirmasi hapus.
///
/// Mengembalikan true hanya jika pengguna menekan tombol Hapus.
Future<bool> showDeleteConfirmation(
  BuildContext context, {
  required String title,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Hapus data?'),
        content: Text('"$title" akan dihapus permanen. Lanjutkan?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      );
    },
  );
  return result ?? false;
}
