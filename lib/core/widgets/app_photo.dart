import 'package:flutter/cupertino.dart';

import '../theme/app_colors.dart';

/// Builds a sized, compressed Unsplash URL for a photo id.
String photoUrl(String photoId, {required int width}) =>
    'https://images.unsplash.com/photo-$photoId'
    '?auto=format&fit=crop&w=$width&q=75';

/// A network photo that shows a neutral placeholder while loading, fades in
/// when ready, and degrades to an icon when offline.
class AppPhoto extends StatelessWidget {
  const AppPhoto(
    this.photoId, {
    super.key,
    required this.width,
    this.fit = BoxFit.cover,
    this.semanticLabel,
  });

  final String photoId;

  /// The logical width the photo is displayed at, used to request an image
  /// that is sharp but no larger than needed.
  final double width;
  final BoxFit fit;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final pixels = width * MediaQuery.devicePixelRatioOf(context);
    // Round up to 200px buckets so nearby sizes share a cached download.
    final requested = ((pixels / 200).ceil() * 200).clamp(200, 1600);

    return ColoredBox(
      color: c.fill,
      child: Image.network(
        photoUrl(photoId, width: requested),
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        semanticLabel: semanticLabel,
        excludeFromSemantics: semanticLabel == null,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded) return child;
          return AnimatedOpacity(
            opacity: frame == null ? 0 : 1,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            child: child,
          );
        },
        errorBuilder:
            (context, error, stackTrace) => Center(
              child: Icon(
                CupertinoIcons.photo,
                color: c.tertiaryLabel,
                size: 28,
              ),
            ),
      ),
    );
  }
}
