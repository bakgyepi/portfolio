// lib/main.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'providers/settings_provider.dart';
import 'theme/app_theme.dart';
import 'screens/home_screen.dart';
import 'services/notification_service.dart';
import 'services/widget_service.dart';
import 'utils/web_fonts.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 상태바 스타일 (날짜 숫자가 크니 immersive하게)
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);

  // 한국어 날짜 포맷 초기화
  await initializeDateFormatting('ko_KR');

  // 알림 서비스 초기화
  await NotificationService.init();

  // 홈 위젯 초기화 & 데이터 업데이트
  await WidgetService.init();
  await WidgetService.update();

  // CDN 커스텀 폰트 로드 (웹 전용)
  await loadWebFonts();

  runApp(
    const ProviderScope(
      child: BuddhistDailyApp(),
    ),
  );
}

class BuddhistDailyApp extends ConsumerWidget {
  const BuddhistDailyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeData = ref.watch(currentThemeProvider);

    return MaterialApp(
      title: '오늘의 법구',
      debugShowCheckedModeBanner: false,
      theme: themeData.toFlutterTheme(),
      home: const HomeScreen(),
    );
  }
}
