/// Formats a like [count] into a compact display string (e.g., `1.2K`).
String formatLikesCount(int count) {
  if (count >= 1000) {
    return '${(count / 1000).toStringAsFixed(1)}K';
  }
  return '$count';
}

/// Formats [seconds] into an `m:ss` playback timestamp string.
String formatDuration(int seconds) {
  final safeSeconds = seconds < 0 ? 0 : seconds;
  final minutes = safeSeconds ~/ 60;
  final remaining = (safeSeconds % 60).toString().padLeft(2, '0');
  return '$minutes:$remaining';
}
