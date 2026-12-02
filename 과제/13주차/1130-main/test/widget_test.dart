import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week13_app/main.dart';
import 'package:week13_app/models/soundtrap_models.dart';
import 'package:week13_app/utils/formatters.dart';

void main() {
  group('Formatters', () {
    test('formatLikesCount formats numbers below and above 1000', () {
      expect(formatLikesCount(0), '0');
      expect(formatLikesCount(999), '999');
      expect(formatLikesCount(1000), '1.0K');
      expect(formatLikesCount(24700), '24.7K');
    });

    test('formatDuration formats seconds into m:ss', () {
      expect(formatDuration(-5), '0:00');
      expect(formatDuration(0), '0:00');
      expect(formatDuration(84), '1:24');
      expect(formatDuration(253), '4:13');
    });
  });

  group('SoundTrapStore', () {
    test('toggles likes, bookmarks, and adds records and comments', () {
      const place = PlaceSpot(
        id: 'p1',
        name: '테스트 공원',
        address: '서울시 중구',
        mapX: 0.5,
        mapY: 0.5,
      );
      final store = SoundTrapStore(
        places: [place],
        records: [
          SoundRecord(
            id: 'r1',
            placeId: 'p1',
            placeName: '테스트 공원',
            songTitle: '초기 곡',
            artist: '가수',
            memo: '메모',
            author: '작성자',
            imageUrl: '',
            colorValue: 0xFF3B82F6,
            likes: 10,
            durationSeconds: 180,
          ),
        ],
      );

      store.toggleLike('r1');
      expect(store.records.first.isLiked, isTrue);
      expect(store.records.first.likes, 11);

      store.toggleBookmark('r1');
      expect(store.bookmarkedRecords, hasLength(1));

      store.addComment('r1', '  좋은 노래네요  ');
      expect(store.records.first.comments.single.text, '좋은 노래네요');

      store.addRecord(
        place: place,
        songTitle: '새 노래',
        artist: '새 가수',
        memo: '새 메모',
      );
      expect(store.records, hasLength(2));
      expect(store.getRecordsByPlace('p1').first.id, 'r1');
    });
  });

  testWidgets('HomeMapScreen -> RankingScreen -> DetailScreen flow works', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('SoundTrap'), findsOneWidget);
    expect(find.text('한강공원'), findsOneWidget);
    expect(find.text('인기 음악 보기'), findsOneWidget);
    expect(find.text('추가하기'), findsOneWidget);

    await tester.tap(find.text('인기 음악 보기'));
    await tester.pumpAndSettle();

    expect(find.text('한강공원 인기 음악 TOP 5'), findsOneWidget);
    expect(find.text('밤편지'), findsOneWidget);
    expect(find.text('아이유 (IU)'), findsOneWidget);
    expect(find.text('★ 이 장소의 대표곡이에요! >'), findsOneWidget);

    await tester.tap(find.text('밤편지'));
    await tester.pumpAndSettle();

    expect(find.text('이 장소의 다른 기록들'), findsOneWidget);
    expect(find.text('보관함에 추가됨'), findsOneWidget);
    expect(find.text('좋아요'), findsOneWidget);
  });

  testWidgets('Bottom navigation switches to ArchiveScreen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byIcon(Icons.library_music_outlined));
    await tester.pumpAndSettle();

    expect(find.text('내 보관함'), findsOneWidget);
    expect(find.text('밤편지'), findsOneWidget);
  });

  testWidgets('Adding a record updates HomeMapScreen and RankingScreen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.enterText(find.byType(TextField).first, '여의도');
    await tester.pumpAndSettle();
    expect(find.text('여의도 물빛광장'), findsOneWidget);

    await tester.tap(find.text('추가하기'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, '노래 제목'),
      '테스트 곡',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, '아티스트'),
      '테스트 아티스트',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, '이 장소에서의 감성 메모'),
      '여의도에서 들은 곡',
    );
    await tester.tap(find.text('기록 등록하기'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('인기 음악 보기'));
    await tester.pumpAndSettle();
    expect(find.text('여의도 물빛광장 인기 음악 TOP 5'), findsOneWidget);
    expect(find.text('테스트 곡'), findsOneWidget);
  });

  testWidgets('DetailScreen toggles bookmark and adds comment', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('인기 음악 보기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('밤편지'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, '댓글 남기기...'),
      '정말 좋아요',
    );
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();
    expect(find.text('댓글 (1)'), findsOneWidget);
    expect(find.text('나: 정말 좋아요'), findsOneWidget);

    await tester.tap(find.text('보관함에 추가됨'));
    await tester.pumpAndSettle();
    expect(find.text('보관함에 추가'), findsOneWidget);
  });
}
