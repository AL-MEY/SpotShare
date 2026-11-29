import 'dart:ui';

// Couleurs d'encre : elles font partie de l'image produite, pas du thème de l'app (les mêmes en clair et en sombre).
const annotationColors = [
  Color(0xFFE53935),
  Color(0xFFFFD600),
  Color(0xFFFFFFFF),
  Color(0xFF000000),
];

// Un trait dessiné sur la photo.
class AnnotationStroke {
  const AnnotationStroke({required this.points, required this.color});

  // Épaisseur du trait, en proportion de la largeur de l'image.
  static const relativeWidth = 0.012;

  // Positions entre 0 et 1 (proportion de l'image) : le même trait se redessine à l'écran et dans le fichier final.
  final List<Offset> points;
  final Color color;

  AnnotationStroke extendedTo(Offset point) =>
      AnnotationStroke(points: [...points, point], color: color);
}
