import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/spot/data/mappers/review_reply_mapper.dart';
import 'package:spotshare/features/spot/data/models/review_reply_dto.dart';
import 'package:spotshare/features/spot/domain/entities/review_reply.dart';

void main() {
  final createdAt = DateTime(2026, 11);

  ReviewReplyDto dto({String? authorId = 'u1', String? text = 'Merci'}) =>
      ReviewReplyDto(
        id: 'r1',
        authorId: authorId,
        text: text,
        createdAt: createdAt,
      );

  test('convertit un DTO valide en entité', () {
    expect(
      dto().toEntity(),
      ReviewReply(
        id: 'r1',
        authorId: 'u1',
        text: 'Merci',
        createdAt: createdAt,
      ),
    );
  });

  test('auteur ou texte absent ou vide donne null', () {
    expect(dto(authorId: null).toEntity(), isNull);
    expect(dto(text: null).toEntity(), isNull);
    expect(dto(text: '').toEntity(), isNull);
    expect(dto(authorId: '').toEntity(), isNull);
  });
}
