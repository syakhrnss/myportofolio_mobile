import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/screens/experience_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/utils/date_utils.dart';
import 'package:myportofolio_mobile/utils/validators.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

/// Form untuk tambah Experience
/// Kolomnya mengikuti ExperienceSerializer di Django.
/// Data dikirim ke API dengan token (harus login dulu).
class ExperienceFormPage extends StatefulWidget {
  const ExperienceFormPage({super.key});

  @override
  State<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends State<ExperienceFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _roleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _thumbnailController = TextEditingController();
  final _startController = TextEditingController();
  final _endController = TextEditingController();

  String _category = 'internship';
  DateTime? _startDate;
  DateTime? _endDate;

  /// True jika masih berlangsung (tanggal selesai dikosongkan).
  bool _isOngoing = false;
  bool _isSubmitting = false;

  /// Nilai kategori di API menjadi teks yang ditampilkan.
  static const Map<String, String> _categories = {
    'internship': 'Internship',
    'volunteer': 'Volunteer',
    'committee': 'Committee',
    'organization': 'Organization',
  };

  @override
  void dispose() {
    _titleController.dispose();
    _roleController.dispose();
    _descriptionController.dispose();
    _thumbnailController.dispose();
    _startController.dispose();
    _endController.dispose();
    super.dispose();
  }

  InputDecoration _buildDecoration({
    required String label,
    required String hint,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      labelText: label,
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(5.0)),
    );
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: (isStart ? _startDate : _endDate) ?? now,
      firstDate: DateTime(1990),
      lastDate: DateTime(now.year + 10),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
        _startController.text = formatApiDate(toApiDate(picked));
      } else {
        _endDate = picked;
        _endController.text = formatApiDate(toApiDate(picked));
      }
    });
  }

  void _toggleOngoing(bool value) {
    setState(() {
      _isOngoing = value;
      if (value) {
        _endDate = null;
        _endController.clear();
      }
    });
  }

  void _clearForm() {
    _formKey.currentState!.reset();
    _titleController.clear();
    _roleController.clear();
    _descriptionController.clear();
    _thumbnailController.clear();
    _startController.clear();
    _endController.clear();
    setState(() {
      _category = 'internship';
      _startDate = null;
      _endDate = null;
      _isOngoing = false;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    // Route guard: belum login -> diarahkan ke LoginScreen.
    final loggedIn = await ensureLoggedIn(context);
    if (!mounted || !loggedIn) return;

    final auth = context.read<AuthState>();
    final api = context.read<ApiClient>();
    final token = auth.token;
    if (token == null) return;

    final thumbnail = _thumbnailController.text.trim();
    final newExperience = Experience(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _category,
      thumbnail: thumbnail.isEmpty ? null : thumbnail,
      startedAt: toApiDate(_startDate!),
      endedAt: _isOngoing ? null : toApiDate(_endDate!),
      role: _roleController.text.trim(),
    );

    setState(() {
      _isSubmitting = true;
    });
    try {
      final created = await api.createExperience(newExperience, token: token);
      if (!mounted) return;
      _showSuccessDialog(created);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        // Token tidak valid: hapus sesi lalu minta login ulang.
        await auth.logout();
        if (!mounted) return;
        _showMessage('Sesi login tidak valid. Silakan login ulang.');
        await ensureLoggedIn(context);
      } else if (e.statusCode == 403) {
        _showMessage('Akun ini tidak punya izin menambah experience (403).');
      } else {
        _showMessage('Gagal menyimpan experience (kode ${e.statusCode}).');
      }
    } on Exception {
      if (!mounted) return;
      _showMessage('Tidak bisa terhubung ke server. Pastikan Django berjalan.');
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showSuccessDialog(Experience experience) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Experience berhasil ditambahkan!'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Nama: ${experience.title}'),
                Text('Peran: ${experience.role}'),
                Text('Kategori: ${experience.categoryDisplay}'),
                Text(
                  'Periode: '
                  '${formatDateRange(experience.startedAt, experience.endedAt)}',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Tambah Lagi'),
              onPressed: () {
                Navigator.pop(dialogContext);
                _clearForm();
              },
            ),
            TextButton(
              child: const Text('Lihat Daftar'),
              onPressed: () {
                Navigator.pop(dialogContext);
                // Daftar dibuka baru, jadi data terbaru langsung dimuat.
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ExperienceListScreen(),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Center(child: Text('Add Experience Form')),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // === Nama Experience ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: _titleController,
                  decoration: _buildDecoration(
                    label: "Nama Experience",
                    hint: "Contoh: Staff of Data Science Academy",
                  ),
                  validator: (value) => validateRequiredText(
                    value,
                    fieldName: "Nama experience",
                    maxLength: 255,
                  ),
                ),
              ),

              // === Peran ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: _roleController,
                  decoration: _buildDecoration(
                    label: "Peran",
                    hint: "Contoh: Staff",
                  ),
                  validator: (value) => validateRequiredText(
                    value,
                    fieldName: "Peran",
                    maxLength: 100,
                  ),
                ),
              ),

              // === Kategori ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: DropdownButtonFormField<String>(
                  decoration: _buildDecoration(label: "Kategori", hint: ""),
                  initialValue: _category,
                  items: _categories.entries
                      .map(
                        (entry) => DropdownMenuItem(
                          value: entry.key,
                          child: Text(entry.value),
                        ),
                      )
                      .toList(),
                  onChanged: (newValue) {
                    _category = newValue ?? _category;
                  },
                ),
              ),

              // === Deskripsi ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: _descriptionController,
                  maxLines: 5,
                  decoration: _buildDecoration(
                    label: "Deskripsi",
                    hint: "Ceritakan apa yang kamu kerjakan",
                  ),
                  validator: (value) => validateRequiredText(
                    value,
                    fieldName: "Deskripsi",
                    maxLength: 2000,
                  ),
                ),
              ),

              // === URL Gambar (opsional) ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: _thumbnailController,
                  keyboardType: TextInputType.url,
                  decoration: _buildDecoration(
                    label: "URL Gambar (opsional)",
                    hint: "https://.../gambar.png",
                  ),
                  validator: (value) => validateUrl(
                    value,
                    fieldName: "URL gambar",
                    required: false,
                  ),
                ),
              ),

              // === Tanggal Mulai ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: _startController,
                  readOnly: true,
                  onTap: () => _pickDate(isStart: true),
                  decoration: _buildDecoration(
                    label: "Tanggal Mulai",
                    hint: "Pilih tanggal mulai",
                    suffixIcon: const Icon(Icons.calendar_today),
                  ),
                  validator: (_) => validateRequiredDate(
                    _startDate,
                    fieldName: "Tanggal mulai",
                  ),
                ),
              ),

              // === Switch Masih Berlangsung ===
              SwitchListTile(
                title: const Text('Masih berlangsung'),
                subtitle: const Text('Aktifkan jika belum selesai'),
                value: _isOngoing,
                onChanged: _toggleOngoing,
              ),

              // === Tanggal Selesai ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: _endController,
                  readOnly: true,
                  enabled: !_isOngoing,
                  onTap: () => _pickDate(isStart: false),
                  decoration: _buildDecoration(
                    label: "Tanggal Selesai",
                    hint: _isOngoing
                        ? "Tidak diperlukan"
                        : "Pilih tanggal selesai",
                    suffixIcon: const Icon(Icons.calendar_today),
                  ),
                  validator: (_) => validateEndDate(
                    start: _startDate,
                    end: _endDate,
                    isOngoing: _isOngoing,
                  ),
                ),
              ),

              // === Tombol Simpan ===
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ElevatedButton(
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all(
                        Theme.of(context).colorScheme.secondary,
                      ),
                    ),
                    onPressed: _isSubmitting ? null : _submit,
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text(
                            "Simpan",
                            style: TextStyle(color: Colors.white),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 16.0),
            ],
          ),
        ),
      ),
    );
  }
}
