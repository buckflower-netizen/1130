import 'package:flutter/material.dart';

import '../models/soundtrap_models.dart';

/// Displays a [SoundRecord]'s photo with a color-themed fallback.
class RecordPhotoView extends StatelessWidget {
  /// Creates a [RecordPhotoView] constrained to [width] and [height].
  const RecordPhotoView({
    super.key,
    required this.record,
    required this.width,
    required this.height,
    this.borderRadius = BorderRadius.zero,
  });

  /// The record whose artwork is displayed.
  final SoundRecord record;

  /// Target width of the photo container.
  final double width;

  /// Target height of the photo container.
  final double height;

  /// Corner rounding applied to the photo container.
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final baseColor = Color(record.colorValue);

    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        width: width,
        height: height,
        child: record.imageUrl.isEmpty
            ? _FallbackArtwork(baseColor: baseColor)
            : Image.network(
                record.imageUrl,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) {
                    return child;
                  }
                  return _FallbackArtwork(baseColor: baseColor);
                },
                errorBuilder: (_, _, _) =>
                    _FallbackArtwork(baseColor: baseColor),
              ),
      ),
    );
  }
}

class _FallbackArtwork extends StatelessWidget {
  const _FallbackArtwork({required this.baseColor});

  final Color baseColor;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [baseColor.withValues(alpha: 0.75), baseColor],
        ),
      ),
      child: const Center(
        child: Icon(Icons.music_note_rounded, color: Colors.white, size: 28),
      ),
    );
  }
}
