import 'dart:async';

import 'package:flutter/material.dart';

import '../main.dart';
import '../models/soundtrap_models.dart';
import '../widgets/record_photo.dart';

/// Detail view for a [SoundRecord] with playback controls, memo, and comments.
class DetailScreen extends StatefulWidget {
  const DetailScreen({
    super.key,
    required this.store,
    required this.recordId,
    this.placeRecords,
  });

  final SoundTrapStore store;
  final String recordId;
  final List<SoundRecord>? placeRecords;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final TextEditingController _commentCtrl = TextEditingController();
  late String _currentId;
  bool _playing = true;
  double _posSec = 84;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _currentId = widget.recordId;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_playing) return;
      final rec = _record();
      if (rec == null) return;
      setState(() {
        if (_posSec < rec.durationSeconds) {
          _posSec += 1;
        } else {
          _posSec = 0;
        }
      });
    });
  }

  SoundRecord? _record() {
    final i = widget.store.records.indexWhere((r) => r.id == _currentId);
    return i == -1 ? null : widget.store.records[i];
  }

  @override
  void dispose() {
    _timer?.cancel();
    _commentCtrl.dispose();
    super.dispose();
  }

  String _formatTime(int s) {
    final m = s ~/ 60;
    final rem = (s % 60).toString().padLeft(2, '0');
    return '$m:$rem';
  }

  String _formatLikes(int count) {
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K';
    return '$count';
  }

  void _goPrevious(List<SoundRecord> related, int currentIndex) {
    if (related.length <= 1) return;
    final prevIndex = (currentIndex - 1 + related.length) % related.length;
    setState(() {
      _currentId = related[prevIndex].id;
      _posSec = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final rec = _record();
        if (rec == null) {
          return const Scaffold(body: Center(child: Text('기록이 없습니다.')));
        }

        final related =
            widget.placeRecords ?? widget.store.getRecordsByPlace(rec.placeId);
        final idx = related.isEmpty
            ? 0
            : related
                  .indexWhere((r) => r.id == rec.id)
                  .clamp(0, related.length - 1);
        final totalCount = related.length < 5 ? 5 : related.length;
        final maxSec = rec.durationSeconds.toDouble();
        if (_posSec > maxSec) _posSec = 0;

        return Scaffold(
          backgroundColor: const Color(0xFFF6F8FB),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 20,
                color: Color(0xFF2563EB),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            centerTitle: true,
            title: const SoundTrapBrandLogo(fontSize: 20),
          ),
          body: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    Stack(
                      children: [
                        RecordPhotoView(
                          record: rec,
                          width: double.infinity,
                          height: 205,
                        ),
                        Positioned(
                          left: 12,
                          bottom: 24,
                          child: GestureDetector(
                            onTap: () => _goPrevious(related, idx),
                            child: Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.black.withValues(alpha: 0.45),
                              ),
                              child: const Icon(
                                Icons.chevron_left_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 12,
                          bottom: 24,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${idx + 1}/$totalCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      transform: Matrix4.translationValues(0, -16, 0),
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(22),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              RecordPhotoView(
                                record: rec,
                                width: 58,
                                height: 58,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      rec.songTitle,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF111827),
                                      ),
                                    ),
                                    Text(
                                      rec.artist,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: Color(0xFF6B7280),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              InkWell(
                                onTap: () => widget.store.toggleLike(rec.id),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.favorite_rounded,
                                      size: 16,
                                      color: Color(0xFFEF4444),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      _formatLikes(rec.likes),
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              InkWell(
                                onTap: () =>
                                    setState(() => _playing = !_playing),
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Color(0xFFEFF6FF),
                                  ),
                                  child: Icon(
                                    _playing
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                    color: const Color(0xFF2563EB),
                                    size: 18,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Slider(
                                  value: _posSec,
                                  min: 0,
                                  max: maxSec,
                                  activeColor: const Color(0xFF3B82F6),
                                  inactiveColor: const Color(0xFFDBEAFE),
                                  onChanged: (v) => setState(() => _posSec = v),
                                ),
                              ),
                              Text(
                                '${_formatTime(_posSec.toInt())} / '
                                '${_formatTime(rec.durationSeconds)}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                            ],
                          ),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3F6FA),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              rec.memo,
                              style: const TextStyle(
                                fontSize: 13,
                                height: 1.45,
                                color: Color(0xFF1F2937),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Row(
                            children: [
                              Icon(
                                Icons.photo_camera_outlined,
                                size: 15,
                                color: Color(0xFF374151),
                              ),
                              SizedBox(width: 5),
                              Text(
                                '이 장소의 다른 기록들',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 62,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: related.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 8),
                              itemBuilder: (_, i) {
                                final item = related[i];
                                return GestureDetector(
                                  onTap: () => setState(() {
                                    _currentId = item.id;
                                    _posSec = 0;
                                  }),
                                  child: RecordPhotoView(
                                    record: item,
                                    width: 96,
                                    height: 62,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                widget.store.toggleBookmark(rec.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      rec.isBookmarked
                                          ? '보관함에 저장되었습니다!'
                                          : '보관함에서 제거되었습니다.',
                                    ),
                                    duration: const Duration(seconds: 1),
                                  ),
                                );
                              },
                              icon: Icon(
                                rec.isBookmarked
                                    ? Icons.check_circle_outline_rounded
                                    : Icons.add_circle_outline_rounded,
                                size: 18,
                              ),
                              label: Text(
                                rec.isBookmarked ? '보관함에 추가됨' : '보관함에 추가',
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: const Color(0xFFF3F8FF),
                                foregroundColor: const Color(0xFF2563EB),
                                side: const BorderSide(
                                  color: Color(0xFFBFDBFE),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () => widget.store.toggleLike(rec.id),
                              icon: Icon(
                                rec.isLiked
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                size: 18,
                                color: rec.isLiked
                                    ? const Color(0xFFEF4444)
                                    : const Color(0xFF374151),
                              ),
                              label: const Text(
                                '좋아요',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF1F2937),
                                side: const BorderSide(
                                  color: Color(0xFFD1D5DB),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                              ),
                            ),
                          ),
                          if (rec.comments.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            Text(
                              '댓글 (${rec.comments.length})',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 6),
                            ...rec.comments.map(
                              (c) => Container(
                                margin: const EdgeInsets.only(bottom: 6),
                                padding: const EdgeInsets.all(9),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF9FAFB),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '${c.author}: ${c.text}',
                                  style: const TextStyle(fontSize: 12.5),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SafeArea(
                child: Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _commentCtrl,
                          decoration: InputDecoration(
                            hintText: '댓글 남기기...',
                            isDense: true,
                            filled: true,
                            fillColor: const Color(0xFFF3F4F6),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          if (_commentCtrl.text.trim().isEmpty) return;
                          widget.store.addComment(rec.id, _commentCtrl.text);
                          _commentCtrl.clear();
                        },
                        icon: const Icon(
                          Icons.send_rounded,
                          color: Color(0xFF2563EB),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
