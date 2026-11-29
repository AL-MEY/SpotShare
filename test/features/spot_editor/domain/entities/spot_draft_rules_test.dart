import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/features/spot_editor/domain/entities/draft_media.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft_issue.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft_rules.dart';

import '../../../../helpers/spot_draft_fixtures.dart';

void main() {
  group('title', () {
    test('refuse un titre de 2 caractères, accepte 3', () {
      expect(SpotDraftRules.title('ab'), SpotDraftIssue.titleTooShort);
      expect(SpotDraftRules.title('abc'), isNull);
    });

    test('accepte 80 caractères, refuse 81', () {
      final atLimit = 'a' * Spot.titleMaxLength;

      expect(SpotDraftRules.title(atLimit), isNull);
      expect(SpotDraftRules.title('${atLimit}a'), SpotDraftIssue.titleTooLong);
    });

    test('ne compte pas les espaces autour', () {
      expect(SpotDraftRules.title('  ab  '), SpotDraftIssue.titleTooShort);
    });
  });

  test('description : vide acceptée, 2001 caractères refusés', () {
    final atLimit = 'a' * Spot.descriptionMaxLength;
    final tooLong = SpotDraftRules.description('${atLimit}a');

    expect(SpotDraftRules.description(''), isNull);
    expect(SpotDraftRules.description(atLimit), isNull);
    expect(tooLong, SpotDraftIssue.descriptionTooLong);
  });

  group('address', () {
    test('refuse une adresse vide ou faite d\'espaces', () {
      expect(SpotDraftRules.address(''), SpotDraftIssue.addressMissing);
      expect(SpotDraftRules.address('   '), SpotDraftIssue.addressMissing);
    });

    test('accepte une adresse vide quand allowEmpty est vrai', () {
      expect(SpotDraftRules.address('', allowEmpty: true), isNull);
    });

    test('accepte 200 caractères, refuse 201', () {
      final atLimit = 'a' * Spot.addressMaxLength;
      final tooLong = SpotDraftRules.address('${atLimit}a');

      expect(SpotDraftRules.address(atLimit), isNull);
      expect(tooLong, SpotDraftIssue.addressTooLong);
    });
  });

  test('category et location : absentes refusées', () {
    expect(SpotDraftRules.category(null), SpotDraftIssue.categoryMissing);
    expect(SpotDraftRules.location(null), SpotDraftIssue.locationMissing);
    expect(SpotDraftRules.location(paris), isNull);
  });

  test('media : 0 refusé, 1 et 10 acceptés, 11 refusés', () {
    List<DraftMedia> photos(int count) => List.filled(count, _photo);

    final tooMany = SpotDraftRules.media(photos(Spot.maxMedia + 1));

    expect(SpotDraftRules.media(photos(0)), SpotDraftIssue.mediaMissing);
    expect(SpotDraftRules.media(photos(1)), isNull);
    expect(SpotDraftRules.media(photos(Spot.maxMedia)), isNull);
    expect(tooMany, SpotDraftIssue.tooManyMedia);
  });

  test('tags : 10 acceptés, 11 refusés', () {
    List<String> tags(int count) => List.filled(count, 'tag');

    final tooMany = SpotDraftRules.tags(tags(Spot.maxTags + 1));

    expect(SpotDraftRules.tags(tags(Spot.maxTags)), isNull);
    expect(tooMany, SpotDraftIssue.tooManyTags);
  });

  group('all', () {
    test('un brouillon complet n\'a aucun problème', () {
      expect(SpotDraftRules.all(buildDraft()), isEmpty);
    });

    test('un brouillon vide liste tout ce qui manque', () {
      final issues = SpotDraftRules.all(const SpotDraft());

      expect(issues, hasLength(5));
      expect(issues, contains(SpotDraftIssue.titleTooShort));
      expect(issues, contains(SpotDraftIssue.categoryMissing));
      expect(issues, contains(SpotDraftIssue.addressMissing));
      expect(issues, contains(SpotDraftIssue.locationMissing));
      expect(issues, contains(SpotDraftIssue.mediaMissing));
    });

    test('allowMissingAddress tolère seulement l\'adresse vide', () {
      final draft = buildDraft(address: '', media: const []);

      final issues = SpotDraftRules.all(draft, allowMissingAddress: true);

      expect(issues, {SpotDraftIssue.mediaMissing});
    });
  });

  group('tags', () {
    test('normalizeTag met en minuscules et retire le #', () {
      expect(SpotDraftRules.normalizeTag('  #Café '), 'café');
      expect(SpotDraftRules.normalizeTag('## Vue'), 'vue');
    });

    test('normalizeTag refuse un tag vide ou trop long', () {
      final tooLong = 'a' * (Spot.tagMaxLength + 1);

      expect(SpotDraftRules.normalizeTag(' # '), isNull);
      expect(SpotDraftRules.normalizeTag(tooLong), isNull);
    });

    test('normalizeTag refuse une virgule, interdite par les règles', () {
      expect(SpotDraftRules.normalizeTag('calme,vue'), isNull);
    });

    test('cleanTags coupe un texte aux virgules', () {
      final tags = SpotDraftRules.cleanTags(['Calme, #Vue,', 'terrasse']);

      expect(tags, ['calme', 'vue', 'terrasse']);
    });

    test('cleanTags retire les doublons en gardant l\'ordre', () {
      final tags = SpotDraftRules.cleanTags(['Calme', '#calme', '', 'Vue']);

      expect(tags, ['calme', 'vue']);
    });
  });

  test('clean retire les espaces des textes et nettoie les tags', () {
    final draft = buildDraft(
      title: '  Café  ',
      description: ' Bon ',
      address: ' 1 rue ',
      tags: const ['#Calme'],
    );

    final cleaned = SpotDraftRules.clean(draft);

    expect(cleaned.title, 'Café');
    expect(cleaned.description, 'Bon');
    expect(cleaned.address, '1 rue');
    expect(cleaned.tags, ['calme']);
  });

  group('validated', () {
    test('renvoie le brouillon nettoyé quand il est valide', () {
      final draft = buildDraft(title: '  Café  ');

      expect(SpotDraftRules.validated(draft).title, 'Café');
    });

    test('lève une ArgumentError quand il est invalide', () {
      final draft = buildDraft(title: 'ab');

      expect(() => SpotDraftRules.validated(draft), throwsArgumentError);
    });
  });

  group('hors ligne', () {
    test('une position sans adresse suffit', () {
      expect(SpotDraftRules.allOffline(buildDraft(address: '')), isEmpty);
    });

    test('une adresse sans position suffit', () {
      final draft = SpotDraft(
        title: 'Café du coin',
        category: SpotCategory.cafe,
        address: 'place du tertre',
        media: buildDraft().media,
      );

      expect(SpotDraftRules.allOffline(draft), isEmpty);
      expect(SpotDraftRules.validatedOffline(draft).location, isNull);
    });

    test('sans adresse ni position, les deux manquent', () {
      final draft = SpotDraft(
        title: 'Café du coin',
        category: SpotCategory.cafe,
        media: buildDraft().media,
      );

      expect(SpotDraftRules.allOffline(draft), {
        SpotDraftIssue.addressMissing,
        SpotDraftIssue.locationMissing,
      });
      expect(() => SpotDraftRules.validatedOffline(draft), throwsArgumentError);
    });

    test('les autres règles restent exigées', () {
      final issues = SpotDraftRules.allOffline(buildDraft(media: const []));

      expect(issues, {SpotDraftIssue.mediaMissing});
    });
  });
}

const _photo = LocalPhoto('/tmp/photo.jpg');
