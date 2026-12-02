import 'package:flutter/material.dart';

import '../models/soundtrap_models.dart';
import '../widgets/record_photo.dart';
import '../widgets/soundtrap_brand_logo.dart';
import 'add_record_screen.dart';
import 'ranking_screen.dart';

/// Main map screen displaying place pins, search, and quick record creation.
class HomeMapScreen extends StatefulWidget {
  /// Creates a [HomeMapScreen] backed by [store].
  const HomeMapScreen({
    super.key,
    required this.store,
    required this.onOpenArchiveTab,
  });

  /// Shared application store containing places and records.
  final SoundTrapStore store;

  /// Callback invoked when the user triggers the archive shortcut button.
  final VoidCallback onOpenArchiveTab;

  @override
  State<HomeMapScreen> createState() => _HomeMapScreenState();
}

class _HomeMapScreenState extends State<HomeMapScreen> {
  final _searchController = TextEditingController();
  final _quickNoteController = TextEditingController();
  String _query = '';
  PlaceSpot? _selectedPlace;

  @override
  void initState() {
    super.initState();
    if (widget.store.places.isNotEmpty) {
      _selectedPlace = widget.store.places.first;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _quickNoteController.dispose();
    super.dispose();
  }

  bool _matchesPlace(PlaceSpot place, String normalizedQuery) {
    if (normalizedQuery.isEmpty) {
      return true;
    }
    return place.name.toLowerCase().contains(normalizedQuery) ||
        place.address.toLowerCase().contains(normalizedQuery);
  }

  void _selectDefaultPlace() {
    if (widget.store.places.isNotEmpty) {
      setState(() => _selectedPlace = widget.store.places.first);
    }
  }

  @override
  Widget build(BuildContext context) {
    final normalizedQuery = _query.trim().toLowerCase();
    final spots = widget.store.places
        .where((place) => _matchesPlace(place, normalizedQuery))
        .toList();

    final selected = _selectedPlace;
    final currentPlace = spots.isEmpty
        ? null
        : (selected != null && spots.contains(selected)
              ? selected
              : spots.first);

    return SafeArea(
      child: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
            child: Column(
              children: [
                Row(
                  children: [
                    const SoundTrapBrandLogo(fontSize: 22),
                    const Spacer(),
                    IconButton(
                      tooltip: '보관함 열기',
                      onPressed: widget.onOpenArchiveTab,
                      icon: const Icon(
                        Icons.notifications_none_rounded,
                        color: Color(0xFF1E3A8A),
                        size: 25,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        _query = value;
                        final normalized = value.trim().toLowerCase();
                        final matches = widget.store.places.where(
                          (place) => _matchesPlace(place, normalized),
                        );
                        if (normalized.isNotEmpty && matches.isNotEmpty) {
                          _selectedPlace = matches.first;
                        }
                      });
                    },
                    decoration: const InputDecoration(
                      hintText: '장소를 검색해보세요!',
                      hintStyle: TextStyle(
                        color: Color(0xFF8E99A8),
                        fontSize: 14,
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: Color(0xFF8E99A8),
                        size: 21,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final w = constraints.maxWidth;
                    final h = constraints.maxHeight;
                    return InteractiveViewer(
                      minScale: 1.0,
                      maxScale: 2.4,
                      child: SizedBox(
                        width: w,
                        height: h,
                        child: Stack(
                          children: [
                            CustomPaint(
                              size: Size(w, h),
                              painter: _MockupMapPainter(),
                            ),
                            // Center user location glow.
                            Positioned(
                              left: w * 0.48 - 54,
                              top: h * 0.44 - 54,
                              child: Container(
                                width: 108,
                                height: 108,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [
                                      const Color(0xFF3B82F6)
                                          .withValues(alpha: 0.25),
                                      const Color(0xFF3B82F6)
                                          .withValues(alpha: 0.0),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              left: w * 0.48 - 14,
                              top: h * 0.44 - 14,
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFF3B82F6),
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 4,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF2563EB)
                                          .withValues(alpha: 0.35),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            ...spots.map((place) {
                              final isSelected = currentPlace?.id == place.id;
                              return Positioned(
                                left: place.mapX * w - 18,
                                top: place.mapY * h - 18,
                                child: GestureDetector(
                                  onTap: () =>
                                      setState(() => _selectedPlace = place),
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isSelected
                                          ? const Color(0xFF2563EB)
                                          : const Color(0xFF4F8EF7),
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 2.5,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFF2563EB)
                                              .withValues(alpha: 0.28),
                                          blurRadius: 6,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.music_note_rounded,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                if (currentPlace != null)
                  Positioned(
                    left: 60,
                    right: 60,
                    top: 52,
                    child: ListenableBuilder(
                      listenable: widget.store,
                      builder: (context, _) {
                        return _PlaceFloatingCard(
                          place: currentPlace,
                          store: widget.store,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => RankingScreen(
                                  store: widget.store,
                                  initialPlace: currentPlace,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                Positioned(
                  left: 14,
                  bottom: 118,
                  child: _CircleControl(
                    tooltip: '기본 장소로 이동',
                    icon: Icons.near_me_outlined,
                    onTap: _selectDefaultPlace,
                  ),
                ),
                Positioned(
                  right: 14,
                  bottom: 118,
                  child: _CircleControl(
                    tooltip: '내 위치 기준 초기화',
                    icon: Icons.my_location_rounded,
                    onTap: _selectDefaultPlace,
                  ),
                ),
                Positioned(
                  left: 14,
                  right: 14,
                  bottom: 12,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 220,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AddRecordScreen(
                                  store: widget.store,
                                  initialPlace: currentPlace,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.photo_camera_rounded,
                            size: 20,
                          ),
                          label: const Text(
                            '추가하기',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4B89F5),
                            foregroundColor: Colors.white,
                            elevation: 4,
                            shadowColor: const Color(0xFF2563EB)
                                .withValues(alpha: 0.35),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        child: TextField(
                          controller: _quickNoteController,
                          decoration: const InputDecoration(
                            hintText: '빠른 메모를 남겨보세요',
                            hintStyle: TextStyle(
                              color: Color(0xFF9CA3AF),
                              fontSize: 13,
                            ),
                            border: InputBorder.none,
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlaceFloatingCard extends StatelessWidget {
  const _PlaceFloatingCard({
    required this.place,
    required this.store,
    required this.onTap,
  });

  final PlaceSpot place;
  final SoundTrapStore store;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final list = store.getRecordsByPlace(place.id);
    final first = list.isNotEmpty ? list.first : null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          elevation: 6,
          shadowColor: Colors.black.withValues(alpha: 0.14),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  if (first != null)
                    RecordPhotoView(
                      record: first,
                      width: 54,
                      height: 54,
                      borderRadius: BorderRadius.circular(12),
                    )
                  else
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.music_note,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          place.name,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 3),
                        const Row(
                          children: [
                            Icon(
                              Icons.music_note_rounded,
                              size: 14,
                              color: Color(0xFF2563EB),
                            ),
                            SizedBox(width: 2),
                            Text(
                              '인기 음악 보기',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF374151),
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 16,
                              color: Color(0xFF374151),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        CustomPaint(size: const Size(16, 8), painter: _CardPointerPainter()),
      ],
    );
  }
}

class _CardPointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CircleControl extends StatelessWidget {
  const _CircleControl({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white,
        shape: const CircleBorder(),
        elevation: 3,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(icon, color: const Color(0xFF2563EB), size: 20),
          ),
        ),
      ),
    );
  }
}

class _MockupMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = const Color(0xFFF3F4F6),
    );

    final park = Paint()..color = const Color(0xFFDDF3E4);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.04,
          size.height * 0.14,
          size.width * 0.32,
          size.height * 0.22,
        ),
        const Radius.circular(24),
      ),
      park,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.62,
          size.height * 0.08,
          size.width * 0.34,
          size.height * 0.20,
        ),
        const Radius.circular(24),
      ),
      park,
    );

    final river = Path()
      ..moveTo(0, size.height * 0.62)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.72,
        size.width,
        size.height * 0.58,
      );
    canvas.drawPath(
      river,
      Paint()
        ..color = const Color(0xFFBEE3F8)
        ..strokeWidth = 42
        ..style = PaintingStyle.stroke,
    );

    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 7
      ..style = PaintingStyle.stroke;
    for (final x in [0.22, 0.50, 0.78]) {
      canvas.drawLine(
        Offset(size.width * x, 0),
        Offset(size.width * x, size.height),
        road,
      );
    }
    for (final y in [0.24, 0.50, 0.76]) {
      canvas.drawLine(
        Offset(0, size.height * y),
        Offset(size.width, size.height * y),
        road,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
