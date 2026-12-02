# 검수 기록 (Effective Dart & Source Audit Log)

- **대상 프로젝트**: `week13_app` (`lib/`, `test/`)
- **적용 스킬**: `effective-dart` (`Style`, `Documentation`, `Usage`, `Design`) + Flutter/Dart 소스 무결성 검수
- **도구 환경 참고**: 현재 실행 환경에 `flutter`/`dart` CLI가 설치되어 있지 않아 정적 규칙·코드 구조·테스트 코드 수동 전수 검수로 진행함.

---

## 검수 1회차 (Round 1 — 초기 전수 검수)
- **검수 횟수**: 1회
- **남은 개선 항목 수**: 12개
- **상태**: 개선 필요 (`남은 항목 > 0`)

### 발견된 개선 항목 (12건)
1. **[Design / 순환 참조]** `lib/main.dart`에 `SoundTrapBrandLogo`가 정의되어 있어 5개 화면 파일이 모두 `import '../main.dart';`로 순환 참조함 → `lib/widgets/soundtrap_brand_logo.dart`로 분리 필요.
2. **[Design / 중복 로직]** `_formatLikes` 메서드가 `ranking_screen.dart`와 `detail_screen.dart`에 중복 구현됨 → `lib/utils/formatters.dart`로 공통 유틸리티 추출 필요.
3. **[Bug / 상태 동기화]** `HomeMapScreen`이 `widget.store`를 구독하지 않아 기록 추가·좋아요 변경 후에도 `_PlaceFloatingCard`가 즉시 갱신되지 않음 → `ListenableBuilder` 적용 필요.
4. **[Bug / 검색 불일치]** `HomeMapScreen`의 `onChanged`는 대소문자 구분 + 이름만 검색하고, `build`는 소문자 변환 + 이름/주소 검색을 수행함. 또한 검색 결과가 0건일 때도 플로팅 카드가 유지됨 → 검색 필터 로직 통일 및 빈 결과 처리 필요.
5. **[Bug / 런타임 안전성]** `RankingScreen`과 `AddRecordScreen`의 `initState`에서 `widget.store.places.first`를 빈 리스트 검사 없이 호출함 → `PlaceSpot?`으로 안전하게 처리 필요.
6. **[Bug / UI & Slider 경계값]** `DetailScreen`의 페이지 배지가 `related.length < 5 ? 5 : related.length`로 잘못 계산되며, `Slider`의 `max`가 0 이하일 때 예외 위험이 있음 → 실제 개수 표시 및 `clamp` 안전 처리 필요.
7. **[Usage / 관용적 Flutter]** `ChangeNotifier` 구독에 `AnimatedBuilder` 대신 `ListenableBuilder` 사용 필요 (`main.dart`, `archive_screen.dart`, `ranking_screen.dart`, `detail_screen.dart`).
8. **[Style / 중괄호 일관성]** `effective-dart-rules.md`의 흐름 제어 `{}` 규칙에 어긋나는 한 줄 `if` 문이 여러 파일에 존재함 → 모든 `if` 문에 `{}` 적용 필요.
9. **[Style / 타입 추론·생성자·줄 길이]**
   - 불필요한 지역/필드 타입 명시 제거 (`ranking_screen.dart`의 `final Color color`, `home_map_screen.dart`/`detail_screen.dart`의 `TextEditingController` 필드).
   - `SoundRecord` 생성자의 `required` 매개변수가 선택적 매개변수 뒤에 위치함.
   - `main.dart`의 80자 초과 URL 문자열 줄 분리 및 `_seed()`용 불필요한 `late` 제거.
   - `DetailScreen` 스낵바 중복 방지를 위한 `clearSnackBars()` 추가 및 `HomeMapScreen` 빠른 메모 입력창 힌트 추가.
10. **[Documentation & Accessibility]** 공개 클래스/필드/메서드(`PlaceSpot`, `SoundComment`, `SoundRecord`, `SoundTrapBrandLogo`, 유틸 등)에 `///` 문서 주석 보완 및 `IconButton`의 `tooltip` 추가 필요.
11. **[UX / 이미지 로딩]** `RecordPhotoView`에 `loadingBuilder`가 없어 네트워크 이미지 로딩 중 빈 영역이 노출될 수 있음 → 로딩 중 폴백 표시 추가 필요.
12. **[Test]** `test/widget_test.dart`가 기본 탐색 흐름 2건만 검증함 → `SoundTrapStore` 단위 테스트 및 기록 등록·좋아요·북마크·댓글·검색 위젯 테스트 보강 필요.

---

## 검수 2회차 (Round 2 — 1차 수정 후 재검수)
- **검수 횟수**: 2회
- **직전 항목 반영**: 12건 모두 반영 완료
- **남은 개선 항목 수**: 3개
- **상태**: 추가 개선 필요 (`남은 항목 > 0`)

### 추가 발견된 개선 항목 (3건)
1. **[Style / 80자 제한 & 중복 제거]** `lib/screens/add_record_screen.dart` 126, 134, 143행이 81자로 80자 제한을 초과하며, 동일한 공백 검증 `validator` 클로저가 3회 중복됨 → `_requiredValidator` 헬퍼 메서드로 추출 필요.
2. **[Usage / 불필요한 스프레드]** `lib/screens/ranking_screen.dart` 331행의 `if (isFirst) ...[const SizedBox(height: 6)],`는 단일 위젯에 불필요한 `...[...]` 스프레드를 사용함 → `if (isFirst) const SizedBox(height: 6),`로 간소화 필요.
3. **[Test / 검증 정밀도]** `test/widget_test.dart`의 기록 등록 테스트가 `한강공원` TOP 5에서 밀리는 1좋아요 기록 대신, 기존 기록이 없는 `여의도 물빛광장` 등에 등록해 실제 UI에 새 곡이 표시되는지 및 `DetailScreen` 상호작용까지 검증하도록 보강 필요.

---

## 검수 3회차 (Round 3 — 최종 검수)
- **검수 횟수**: 3회
- **직전 항목 반영**: 3건 모두 반영 완료 (추가 `ranking_screen.dart` `_RankBadge` 단일 스프레드도 함께 정리)
- **남은 개선 항목 수**: 0개
- **상태**: 완료 (`effective-dart` 기준 위반 0건, 구조/버그 수정 완료)

### 최종 검증 결과
- **자동 스크립트 점검 (`lib/`, `test/` 전체 `.dart` 파일)**:
  - 80자 초과 줄: 0건
  - `main.dart` 순환 import: 0건
  - `AnimatedBuilder` 잔존: 0건
  - `print()` 호출: 0건
  - 중괄호 생략 제어문(`if (...) return` 등): 0건
  - Import 블록(`dart:` → `package:` → 상대 경로) 알파벳 정렬: 전체 일치
- **CLI 도구(`flutter analyze` / `dart format` / `flutter test`)**: 현재 PC에 `flutter`/`dart` 실행 파일이 없어 미실행 (로컬 Flutter SDK 환경에서 최종 실행 권장).
