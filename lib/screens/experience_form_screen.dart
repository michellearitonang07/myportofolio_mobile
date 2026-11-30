import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class ExperienceFormScreen extends StatefulWidget {
  const ExperienceFormScreen({super.key});

  @override
  State<ExperienceFormScreen> createState() => _ExperienceFormScreenState();
}

class _ExperienceFormScreenState extends State<ExperienceFormScreen> {
  static const _categories = <String, String>{
    'internship': 'Magang',
    'research': 'Penelitian',
    'volunteer': 'Relawan',
    'part-time': 'Paruh waktu',
    'full-time': 'Penuh waktu',
    'freelance': 'Lepas',
  };

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _thumbnailController = TextEditingController();
  final _endedAtController = TextEditingController();
  String _category = 'full-time';
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _thumbnailController.dispose();
    _endedAtController.dispose();
    super.dispose();
  }

  String? _requiredValidator(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi.';
    }
    return null;
  }

  String? _thumbnailValidator(String? value) {
    final input = value?.trim() ?? '';
    if (input.isEmpty) return null;
    if (input.length > 200) return 'URL gambar maksimal 200 karakter.';
    final uri = Uri.tryParse(input);
    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        !['http', 'https'].contains(uri.scheme.toLowerCase())) {
      return 'URL gambar harus menggunakan HTTP atau HTTPS.';
    }
    return null;
  }

  String? _endedAtValidator(String? value) {
    final input = value?.trim() ?? '';
    if (input.isEmpty) return null;
    if (DateTime.tryParse(input) == null) {
      return 'Masukkan tanggal dan waktu ISO yang valid.';
    }
    return null;
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;
    if (!await ensureLoggedIn(context) || !mounted) return;

    final authState = context.read<AuthState>();
    final token = authState.token;
    if (token == null || token.isEmpty) return;

    final endedAtInput = _endedAtController.text.trim();
    setState(() => _isSubmitting = true);
    try {
      final created = await context.read<ApiClient>().createExperience(
        Experience(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          category: _category,
          thumbnail: _thumbnailController.text.trim().isEmpty
              ? null
              : _thumbnailController.text.trim(),
          endedAt: endedAtInput.isEmpty
              ? null
              : DateTime.parse(endedAtInput).toUtc(),
        ),
        token: token,
      );
      if (!mounted) return;
      setState(() => _isSubmitting = false);

      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Experience berhasil disimpan'),
          content: Text('"${created.title}" sudah ditambahkan.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Kembali ke daftar'),
            ),
          ],
        ),
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.statusCode == 401) {
        await authState.logout();
        if (!mounted) return;
        await ensureLoggedIn(context);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Sesi berakhir. Silakan masuk kembali sebelum mencoba.',
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Experience'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                maxLength: 255,
                decoration: const InputDecoration(
                  labelText: 'Judul Pengalaman',
                  hintText: 'Contoh: Staff Human Resources',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => _requiredValidator(value, 'Judul'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi',
                  hintText: 'Jelaskan peran dan kontribusimu',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => _requiredValidator(value, 'Deskripsi'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(),
                ),
                items: _categories.entries
                    .map(
                      (entry) => DropdownMenuItem<String>(
                        value: entry.key,
                        child: Text(entry.value),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
                validator: (value) => value == null ? 'Pilih kategori.' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _thumbnailController,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'URL Gambar/Thumbnail (opsional)',
                  hintText: 'https://example.com/image.jpg',
                  border: OutlineInputBorder(),
                ),
                validator: _thumbnailValidator,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _endedAtController,
                keyboardType: TextInputType.datetime,
                decoration: const InputDecoration(
                  labelText: 'Tanggal Selesai (opsional)',
                  hintText: '2025-01-31T17:00:00Z',
                  helperText: 'Kosongkan jika pengalaman masih berlangsung.',
                  border: OutlineInputBorder(),
                ),
                validator: _endedAtValidator,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submit,
                child: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
