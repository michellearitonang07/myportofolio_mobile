import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';

class ExperienceDetailScreen extends StatelessWidget {
  const ExperienceDetailScreen({required this.experience, super.key});

  final Experience experience;

  String _dateText(DateTime? value) {
    if (value == null) return 'Tidak tersedia';
    return value.toLocal().toString();
  }

  Widget _field(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 4),
          SelectableText(value),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final thumbnail = experience.thumbnail?.trim() ?? '';
    return Scaffold(
      appBar: AppBar(title: Text(experience.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (thumbnail.isNotEmpty) ...[
              Image.network(
                thumbnail,
                errorBuilder: (context, error, stackTrace) => const SizedBox(
                  height: 180,
                  child: Center(child: Text('Gambar tidak dapat dimuat.')),
                ),
              ),
              const SizedBox(height: 16),
            ],
            _field(context, 'ID', experience.id ?? 'Tidak tersedia'),
            _field(context, 'Judul', experience.title),
            _field(context, 'Deskripsi', experience.description),
            _field(context, 'Kategori', experience.category),
            _field(context, 'Label kategori', experience.categoryLabel),
            _field(
              context,
              'URL thumbnail',
              thumbnail.isEmpty ? 'Tidak tersedia' : thumbnail,
            ),
            _field(context, 'Mulai', _dateText(experience.startedAt)),
            _field(context, 'Selesai', _dateText(experience.endedAt)),
            _field(
              context,
              'Masih berlangsung',
              experience.isOngoing ? 'Ya' : 'Tidak',
            ),
            _field(context, 'Jumlah bintang', '${experience.starCount}'),
            _field(
              context,
              'Saya memberi bintang',
              experience.isStarred ? 'Ya' : 'Tidak',
            ),
            _field(
              context,
              'Pemberi bintang',
              experience.starredByNames.isEmpty
                  ? 'Belum ada'
                  : experience.starredByNames,
            ),
          ],
        ),
      ),
    );
  }
}
