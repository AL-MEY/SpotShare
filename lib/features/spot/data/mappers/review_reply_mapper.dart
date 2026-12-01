import 'package:spotshare/features/spot/data/models/review_reply_dto.dart';
import 'package:spotshare/features/spot/domain/entities/review_reply.dart';

extension ReviewReplyDtoMapper on ReviewReplyDto {
  // Null si l'auteur ou le texte manque : réponse mal formée écartée.
  ReviewReply? toEntity() {
    final author = authorId;
    final content = text;
    if (author == null || author.isEmpty) return null;
    if (content == null || content.isEmpty) return null;
    return ReviewReply(
      id: id,
      authorId: author,
      text: content,
      createdAt: createdAt,
    );
  }
}
