import 'package:spotshare/features/spot/domain/entities/spot_media.dart';

// Un média du formulaire : soit un fichier de l'appareil, soit un média déjà en ligne.
sealed class DraftMedia {
  const DraftMedia();
}

// Photo choisie sur l'appareil, pas encore envoyée : le domaine ne voit que son chemin.
final class LocalPhoto extends DraftMedia {
  const LocalPhoto(this.path);

  final String path;

  @override
  bool operator ==(Object other) => other is LocalPhoto && other.path == path;

  @override
  int get hashCode => Object.hash(LocalPhoto, path);
}

// Média déjà publié (mode édition), conservé tel quel.
final class ExistingMedia extends DraftMedia {
  const ExistingMedia(this.media);

  final SpotMedia media;

  @override
  bool operator ==(Object other) =>
      other is ExistingMedia && other.media == media;

  @override
  int get hashCode => Object.hash(ExistingMedia, media);
}
