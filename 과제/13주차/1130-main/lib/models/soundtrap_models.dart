import 'package:flutter/foundation.dart';

/// A map location where users can discover and attach music memories.
class PlaceSpot {
  /// Creates an immutable [PlaceSpot] at normalized map coordinates.
  const PlaceSpot({
    required this.id,
    required this.name,
    required this.address,
    required this.mapX,
    required this.mapY,
  });

  /// Unique identifier for this place.
  final String id;

  /// Display name of the place.
  final String name;

  /// Street address shown in search and metadata.
  final String address;

  /// Normalized horizontal map position in `[0.0, 1.0]`.
  final double mapX;

  /// Normalized vertical map position in `[0.0, 1.0]`.
  final double mapY;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is PlaceSpot && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// A user comment on a [SoundRecord].
class SoundComment {
  /// Creates a [SoundComment] authored by [author] with [text].
  const SoundComment({required this.author, required this.text});

  /// Display name of the comment author.
  final String author;

  /// Body text of the comment.
  final String text;
}

/// A music memory attached to a specific [PlaceSpot].
class SoundRecord {
  /// Creates a [SoundRecord] linked to a [PlaceSpot].
  SoundRecord({
    required this.id,
    required this.placeId,
    required this.placeName,
    required this.songTitle,
    required this.artist,
    required this.memo,
    required this.author,
    required this.imageUrl,
    required this.colorValue,
    required this.likes,
    required this.durationSeconds,
    this.isLiked = false,
    this.isBookmarked = false,
    List<SoundComment>? comments,
  }) : comments = comments ?? [];

  /// Unique identifier for this record.
  final String id;

  /// Identifier of the associated [PlaceSpot].
  final String placeId;

  /// Name of the associated [PlaceSpot].
  final String placeName;

  /// Title of the attached song.
  final String songTitle;

  /// Performing artist of the attached song.
  final String artist;

  /// User memo describing the mood or memory.
  final String memo;

  /// Display name of the record creator.
  final String author;

  /// Optional network image URL for cover artwork.
  final String imageUrl;

  /// ARGB color integer used for fallback artwork gradients.
  final int colorValue;

  /// Total playback duration in seconds.
  final int durationSeconds;

  /// Current number of likes on this record.
  int likes;

  /// Whether the current user has liked this record.
  bool isLiked;

  /// Whether the current user has bookmarked this record.
  bool isBookmarked;

  /// Comments posted on this record.
  final List<SoundComment> comments;
}

/// In-memory store managing places, sound records, likes, and bookmarks.
class SoundTrapStore extends ChangeNotifier {
  /// Creates a [SoundTrapStore] seeded with [places] and [records].
  SoundTrapStore({
    required List<PlaceSpot> places,
    required List<SoundRecord> records,
  }) : _places = List.of(places),
       _records = List.of(records);

  final List<PlaceSpot> _places;
  final List<SoundRecord> _records;

  /// All registered map places.
  List<PlaceSpot> get places => List.unmodifiable(_places);

  /// All sound records.
  List<SoundRecord> get records => List.unmodifiable(_records);

  /// All records currently saved in the user's archive.
  List<SoundRecord> get bookmarkedRecords =>
      _records.where((r) => r.isBookmarked).toList();

  /// Returns records for [placeId] sorted by likes descending.
  List<SoundRecord> getRecordsByPlace(String placeId) {
    return _records.where((r) => r.placeId == placeId).toList()
      ..sort((a, b) => b.likes.compareTo(a.likes));
  }

  /// Toggles the like state of the record matching [recordId].
  void toggleLike(String recordId) {
    final index = _records.indexWhere((r) => r.id == recordId);
    if (index == -1) {
      return;
    }

    final record = _records[index];
    record.isLiked = !record.isLiked;
    record.likes += record.isLiked ? 1 : -1;
    if (record.likes < 0) {
      record.likes = 0;
    }
    notifyListeners();
  }

  /// Toggles the bookmark state of the record matching [recordId].
  void toggleBookmark(String recordId) {
    final index = _records.indexWhere((r) => r.id == recordId);
    if (index == -1) {
      return;
    }

    _records[index].isBookmarked = !_records[index].isBookmarked;
    notifyListeners();
  }

  /// Appends a new comment to the record matching [recordId].
  void addComment(String recordId, String text, {String author = '나'}) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return;
    }

    final index = _records.indexWhere((r) => r.id == recordId);
    if (index == -1) {
      return;
    }

    _records[index].comments.add(SoundComment(author: author, text: trimmed));
    notifyListeners();
  }

  /// Adds a new [SoundRecord] for [place] and notifies listeners.
  void addRecord({
    required PlaceSpot place,
    required String songTitle,
    required String artist,
    required String memo,
    String author = '나',
    String imageUrl = '',
    int colorValue = 0xFF3B82F6,
    int durationSeconds = 210,
  }) {
    final newRecord = SoundRecord(
      id: 'rec_${DateTime.now().microsecondsSinceEpoch}',
      placeId: place.id,
      placeName: place.name,
      songTitle: songTitle.trim(),
      artist: artist.trim(),
      memo: memo.trim(),
      author: author,
      imageUrl: imageUrl,
      colorValue: colorValue,
      likes: 1,
      durationSeconds: durationSeconds,
      isLiked: true,
    );
    _records.insert(0, newRecord);
    notifyListeners();
  }
}
