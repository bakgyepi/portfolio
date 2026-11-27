# buddhist_daily — Flutter 앱 구조

## 디렉토리 구조

```
lib/
├── main.dart                        # 앱 진입점
├── data/
│   └── quotes.dart                  # 말씀 데이터 + 날짜 기반 선택 로직
├── theme/
│   └── app_theme.dart               # 테마 모델 + 3가지 테마 정의
├── providers/
│   └── settings_provider.dart       # Riverpod 상태관리 (테마/폰트/크기)
├── screens/
│   └── home_screen.dart             # 메인 화면 (날짜 + 말씀)
└── widgets/
    └── settings_bottom_sheet.dart   # 설정 바텀시트
```

## 시작하기

```bash
flutter pub get
flutter run
```

## 테마 추가하는 법

1. `lib/theme/app_theme.dart` 에서 `AppThemeId` enum에 값 추가
2. `kAppThemes` map에 `AppThemeData` 하나 추가
3. 끝 — 바텀시트에 자동으로 반영됨

## 다음 단계

- [ ] `flutter_local_notifications` 로 매일 아침 알림 설정
- [ ] `home_widget` 패키지로 iOS WidgetKit / Android Glance 연동
- [ ] 말씀 즐겨찾기 기능 (Hive 또는 SQLite)
- [ ] 말씀 공유 기능 (screenshot + share_plus)
