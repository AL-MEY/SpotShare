import 'package:spotshare/core/database/local_first_stream.dart';
import 'package:spotshare/features/spot/data/datasources/spot_author_local_data_source.dart';
import 'package:spotshare/features/spot/data/datasources/spot_author_remote_data_source.dart';
import 'package:spotshare/features/spot/data/mappers/spot_author_mapper.dart';
import 'package:spotshare/features/spot/domain/entities/spot_author.dart';
import 'package:spotshare/features/spot/domain/repositories/spot_author_repository.dart';

class FirebaseSpotAuthorRepository implements SpotAuthorRepository {
  const FirebaseSpotAuthorRepository(this._remote, this._local);

  final SpotAuthorRemoteDataSource _remote;
  final SpotAuthorLocalDataSource _local;

  @override
  Stream<SpotAuthor?> watchAuthor(String userId) => LocalFirstStream(
    query: _local.author(userId),
    toValue: (rows) => rows.firstOrNull?.toEntity(),
    remote: _remote.watchAuthor(userId),
    save: (answer) async {
      final author = answer.data;
      if (author != null) {
        await _local.save(author.toRow());
      } else if (!answer.isFromCache) {
        await _local.delete(userId);
      }
    },
    // Hors ligne, un auteur jamais chargé reste en attente : pas de message d'erreur pour un nom.
    emptyMeaning: (answer) => answer.data == null && !answer.isFromCache
        ? EmptyMeaning.reallyEmpty
        : EmptyMeaning.keepWaiting,
  ).stream;
}
