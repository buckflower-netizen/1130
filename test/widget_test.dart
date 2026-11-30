import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:week13_app/main.dart';

void main() {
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
}
