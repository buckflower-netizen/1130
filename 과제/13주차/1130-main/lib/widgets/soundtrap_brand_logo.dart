import 'package:flutter/material.dart';

/// Brand wordmark widget displayed in SoundTrap app headers.
class SoundTrapBrandLogo extends StatelessWidget {
  /// Creates a [SoundTrapBrandLogo] scaled around [fontSize].
  const SoundTrapBrandLogo({super.key, this.fontSize = 22});

  /// Base font size for the wordmark text and surrounding emblem.
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: fontSize + 4,
          height: fontSize + 4,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF4F8EF7), Color(0xFF2563EB)],
            ),
          ),
          child: Icon(
            Icons.music_note_rounded,
            color: Colors.white,
            size: fontSize * 0.65,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          'SoundTrap',
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            color: const Color(0xFF2563EB),
          ),
        ),
      ],
    );
  }
}
