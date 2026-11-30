import 'package:flutter/foundation.dart';

/// A map location where users can discover and attach music memories.
class PlaceSpot {
  const PlaceSpot({
    required this.id,
    required this.name,
    required this.address,
    required this.mapX,
    required this.mapY,
  });

  final String id;
  final String name;
  final String address;
  final double mapX;
  final double mapY;
}

/// A user comment on a [SoundRecord].
class SoundComment {
  const SoundComment({required this.author, required this.text});

  final String author;
  final String text;
}

/// A music memory attached to a specific [PlaceSpot].
class SoundRecord {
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
    this.isLiked = false,
    this.isBookmarked = false,
    required this.durationSeconds,
    List<SoundComment>? comments,
  }) : comments = comments ?? [];

  final String id;
  final String placeId;
  final String placeName;
  final String songTitle;
  final String artist;
  final String memo;
  final String author;
  final String imageUrl;
  final int colorValue;
  int likes;
  bool isLiked;
  bool isBookmarked;
  final int durationSeconds;
  final List<SoundComment> comments;
}

/// In-memory store managing places, sound records, likes, and bookmarks.
class SoundTrapStore extends ChangeNotifier {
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
    final filtered = _records.where((r) => r.placeId == placeId).toList()
      ..sort((a, b) => b.likes.compareTo(a.likes));
    return filtered;
  }

  /// Toggles the like state of the record matching [recordId].
  void toggleLike(String recordId) {
    final index = _records.indexWhere((r) => r.id == recordId);
    if (index == -1) return;

    final record = _records[index];
    record.isLiked = !record.isLiked;
    record.likes += record.isLiked ? 1 : -1;
    notifyListeners();
  }

  /// Toggles the bookmark state of the record matching [recordId].
  void toggleBookmark(String recordId) {
    final index = _records.indexWhere((r) => r.id == recordId);
    if (index == -1) return;

    _records[index].isBookmarked = !_records[index].isBookmarked;
    notifyListeners();
  }

  /// Appends a new comment to the record matching [recordId].
  void addComment(String recordId, String text, {String author = '나'}) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final index = _records.indexWhere((r) => r.id == recordId);
    if (index == -1) return;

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
      isLiked: true,
      durationSeconds: durationSeconds,
    );
    _records.insert(0, newRecord);
    notifyListeners();
  }
}
