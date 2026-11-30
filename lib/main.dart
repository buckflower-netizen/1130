import 'package:flutter/material.dart';

import 'models/soundtrap_models.dart';
import 'screens/archive_screen.dart';
import 'screens/home_map_screen.dart';
import 'screens/ranking_screen.dart';

void main() {
  runApp(const MyApp());
}

/// Root application widget for SoundTrap.
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final SoundTrapStore _store = _seed();
  int _tabIndex = 0;

  SoundTrapStore _seed() {
    const places = [
      PlaceSpot(
        id: 'hangang',
        name: '한강공원',
        address: '서울 영등포구 여의동로 330',
        mapX: 0.78,
        mapY: 0.34,
      ),
      PlaceSpot(
        id: 'namsan',
        name: '남산타워',
        address: '서울 용산구 남산공원길 105',
        mapX: 0.14,
        mapY: 0.43,
      ),
      PlaceSpot(
        id: 'seongsu',
        name: '성수동 카페거리',
        address: '서울 성동구 연무장길',
        mapX: 0.73,
        mapY: 0.48,
      ),
      PlaceSpot(
        id: 'yeouido',
        name: '여의도 물빛광장',
        address: '서울 영등포구 여의도동 84-4',
        mapX: 0.33,
        mapY: 0.56,
      ),
      PlaceSpot(
        id: 'banpo',
        name: '반포 달빛무지개분수',
        address: '서울 서초구 신반포로11길 40',
        mapX: 0.52,
        mapY: 0.67,
      ),
    ];

    final records = [
      SoundRecord(
        id: 'rec_1',
        placeId: 'hangang',
        placeName: '한강공원',
        songTitle: '밤편지',
        artist: '아이유 (IU)',
        memo: '한강공원에서 들으니 더 좋은 노래예요!\n노을과 함께하는 밤편지 💙',
        author: '노을산책',
        imageUrl: 'https://images.unsplash.com/photo-1517154421773-0529f29ea451?auto=format&fit=crop&w=900&q=80',
        colorValue: 0xFF3B82F6,
        likes: 24700,
        isBookmarked: true,
        durationSeconds: 253,
        comments: [],
      ),
      SoundRecord(
        id: 'rec_2',
        placeId: 'hangang',
        placeName: '한강공원',
        songTitle: '벚꽃 엔딩',
        artist: '버스커버스커',
        memo: '봄바람 불 때 한강에서 빠질 수 없는 곡 🌸',
        author: '여의도산책러',
        imageUrl: 'https://images.unsplash.com/photo-1522383225653-ed111181a951?auto=format&fit=crop&w=600&q=80',
        colorValue: 0xFFF472B6,
        likes: 18900,
        durationSeconds: 262,
      ),
      SoundRecord(
        id: 'rec_3',
        placeId: 'hangang',
        placeName: '한강공원',
        songTitle: '서울의 달',
        artist: '아이유',
        memo: '강변 야경 보며 듣는 명곡 🌙',
        author: '야경러버',
        imageUrl: 'https://images.unsplash.com/photo-1538485399081-7191377e8241?auto=format&fit=crop&w=600&q=80',
        colorValue: 0xFF2563EB,
        likes: 16200,
        durationSeconds: 245,
      ),
      SoundRecord(
        id: 'rec_4',
        placeId: 'hangang',
        placeName: '한강공원',
        songTitle: '여행을 떠나요',
        artist: 'god',
        memo: '주말 피크닉 분위기 UP!',
        author: '피크닉',
        imageUrl: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=600&q=80',
        colorValue: 0xFF0EA5E9,
        likes: 14800,
        durationSeconds: 215,
      ),
      SoundRecord(
        id: 'rec_5',
        placeId: 'hangang',
        placeName: '한강공원',
        songTitle: '우리의 계절',
        artist: '멜로망스',
        memo: '선선한 저녁 바람과 찰떡이에요.',
        author: '한강러',
        imageUrl: 'https://images.unsplash.com/photo-1506744038136-46273834b3fb?auto=format&fit=crop&w=600&q=80',
        colorValue: 0xFF6366F1,
        likes: 13900,
        durationSeconds: 230,
      ),
      SoundRecord(
        id: 'rec_6',
        placeId: 'namsan',
        placeName: '남산타워',
        songTitle: '모든 날, 모든 순간',
        artist: '폴킴',
        memo: '케이블카 타고 올라가며 듣기 좋아요.',
        author: '남산뷰',
        imageUrl: '',
        colorValue: 0xFF3B82F6,
        likes: 8200,
        durationSeconds: 210,
      ),
      SoundRecord(
        id: 'rec_7',
        placeId: 'seongsu',
        placeName: '성수동 카페거리',
        songTitle: 'Square',
        artist: '백예린',
        memo: '성수동 오후 햇살과 어울리는 사운드 ☕',
        author: '성수커피',
        imageUrl: '',
        colorValue: 0xFF10B981,
        likes: 6400,
        durationSeconds: 260,
      ),
    ];

    return SoundTrapStore(places: places, records: records);
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SoundTrap',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3B82F6)),
        useMaterial3: true,
      ),
      home: Scaffold(
        body: IndexedStack(
          index: _tabIndex,
          children: [
            HomeMapScreen(
              store: _store,
              onOpenArchiveTab: () => setState(() => _tabIndex = 2),
            ),
            RankingScreen(store: _store, showBackButton: false),
            ArchiveScreen(store: _store),
            _MyPageTab(store: _store),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tabIndex,
          height: 64,
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFEAF2FF),
          onDestinationSelected: (index) => setState(() => _tabIndex = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded, color: Color(0xFF2563EB)),
              label: '홈',
            ),
            NavigationDestination(
              icon: Icon(Icons.emoji_events_outlined),
              selectedIcon: Icon(
                Icons.emoji_events_rounded,
                color: Color(0xFF2563EB),
              ),
              label: '주변 랭킹',
            ),
            NavigationDestination(
              icon: Icon(Icons.library_music_outlined),
              selectedIcon: Icon(
                Icons.library_music_rounded,
                color: Color(0xFF2563EB),
              ),
              label: '보관함',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(
                Icons.person_rounded,
                color: Color(0xFF2563EB),
              ),
              label: '마이',
            ),
          ],
        ),
      ),
    );
  }
}

class _MyPageTab extends StatelessWidget {
  const _MyPageTab({required this.store});

  final SoundTrapStore store;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final likedCount = store.records.where((r) => r.isLiked).length;
        final savedCount = store.bookmarkedRecords.length;

        return SafeArea(
          child: Column(
            children: [
              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: const Row(
                  children: [
                    SoundTrapBrandLogo(fontSize: 22),
                    Spacer(),
                    Text(
                      '마이',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatItem(
                        label: '전체 기록',
                        value: '${store.records.length}',
                      ),
                      _StatItem(label: '보관함', value: '$savedCount'),
                      _StatItem(label: '좋아요', value: '$likedCount'),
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

class _StatItem extends StatelessWidget {
  const _StatItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Color(0xFF2563EB),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
        ),
      ],
    );
  }
}

/// Brand wordmark widget displayed in app headers.
class SoundTrapBrandLogo extends StatelessWidget {
  const SoundTrapBrandLogo({super.key, this.fontSize = 22});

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
