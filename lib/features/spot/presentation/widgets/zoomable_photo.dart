import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_preview_image.dart';

class ZoomablePhoto extends StatefulWidget {
  const ZoomablePhoto({super.key, required this.url, this.onZoomChanged});

  final String url;
  // Signale le zoom au pager, bloqué tant que la photo est agrandie.
  final ValueChanged<bool>? onZoomChanged;

  @override
  State<ZoomablePhoto> createState() => _ZoomablePhotoState();
}

class _ZoomablePhotoState extends State<ZoomablePhoto> {
  final _transformation = TransformationController();
  bool _zoomed = false;

  @override
  void initState() {
    super.initState();
    _transformation.addListener(_onTransform);
  }

  void _onTransform() {
    final zoomed = _transformation.value.getMaxScaleOnAxis() > 1;
    if (zoomed == _zoomed) return;
    _zoomed = zoomed;
    widget.onZoomChanged?.call(zoomed);
  }

  @override
  void dispose() {
    _transformation.removeListener(_onTransform);
    _transformation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appTheme.colors;
    final icon = Center(
      child: Icon(Icons.image_outlined, color: colors.onInverse),
    );
    final galleryWidth =
        MediaQuery.sizeOf(context).width *
        MediaQuery.devicePixelRatioOf(context);
    return InteractiveViewer(
      transformationController: _transformation,
      maxScale: 4,
      // Aperçu = l'image de la galerie, puis la pleine résolution pour le zoom.
      child: SpotPreviewImage(
        url: widget.url,
        previewWidth: galleryWidth.round(),
        fit: BoxFit.contain,
        fallback: icon,
      ),
    );
  }
}
