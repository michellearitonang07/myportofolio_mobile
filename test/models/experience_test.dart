import 'package:flutter_test/flutter_test.dart';
import 'package:myportofolio_mobile/models/experience.dart';

void main() {
  group('Experience', () {
    test('deserializes all fields returned by ExperienceSerializer', () {
      final experience = Experience.fromJson({
        'id': 'experience-id',
        'title': 'Research Assistant',
        'description': 'Supported a usability study.',
        'category': 'research',
        'category_label': 'Penelitian',
        'thumbnail': 'https://example.test/research.png',
        'started_at': '2025-01-02T03:04:05Z',
        'ended_at': '2025-06-02T03:04:05Z',
        'is_ongoing': false,
        'star_count': 4,
        'is_starred': true,
        'starred_by_names': 'Ari, Bima',
      });

      expect(experience.id, 'experience-id');
      expect(experience.title, 'Research Assistant');
      expect(experience.description, 'Supported a usability study.');
      expect(experience.category, 'research');
      expect(experience.categoryLabel, 'Penelitian');
      expect(experience.thumbnail, 'https://example.test/research.png');
      expect(experience.startedAt, DateTime.utc(2025, 1, 2, 3, 4, 5));
      expect(experience.endedAt, DateTime.utc(2025, 6, 2, 3, 4, 5));
      expect(experience.isOngoing, isFalse);
      expect(experience.starCount, 4);
      expect(experience.isStarred, isTrue);
      expect(experience.starredByNames, 'Ari, Bima');
    });

    test('serializes only writable serializer fields', () {
      final experience = Experience(
        id: 'client-id',
        title: 'Research Assistant',
        description: 'Supported a usability study.',
        category: 'research',
        categoryLabel: 'Penelitian',
        thumbnail: null,
        startedAt: DateTime.utc(2024),
        endedAt: null,
        isOngoing: true,
        starCount: 99,
        isStarred: true,
        starredByNames: 'Ari',
      );

      expect(experience.toJson(), {
        'title': 'Research Assistant',
        'description': 'Supported a usability study.',
        'category': 'research',
        'thumbnail': null,
        'ended_at': null,
      });
    });
  });
}
