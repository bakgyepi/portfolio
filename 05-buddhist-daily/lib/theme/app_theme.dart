// lib/theme/app_theme.dart

import 'package:flutter/material.dart';

// ── 테마 ID ──────────────────────────────────────────────
// 나중에 테마 추가할 때 여기에 값만 추가하면 됨
enum AppThemeId { light, dark, green }

// ── 테마 데이터 모델 ──────────────────────────────────────
class AppThemeData {
  final AppThemeId id;
  final String label;
  final Color bg;
  final Color fg;         // 날짜 숫자, 말씀 텍스트
  final Color fg2;        // 요일, 연월
  final Color fg3;        // 출처, 구분선
  final Color swatchBorder;
  final Brightness brightness;

  const AppThemeData({
    required this.id,
    required this.label,
    required this.bg,
    required this.fg,
    required this.fg2,
    required this.fg3,
    required this.swatchBorder,
    required this.brightness,
  });

  // Flutter ThemeData로 변환
  ThemeData toFlutterTheme() {
    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: fg,
        onPrimary: bg,
        secondary: fg2,
        onSecondary: bg,
        surface: bg,
        onSurface: fg,
        background: bg,
        onBackground: fg,
        error: Colors.red,
        onError: Colors.white,
      ),
      textTheme: TextTheme(
        // 날짜 숫자 (96px)
        displayLarge: TextStyle(
          color: fg,
          fontSize: 96,
          fontWeight: FontWeight.w300,
          letterSpacing: -4,
          height: 1,
        ),
        // 요일 (13px)
        labelSmall: TextStyle(
          color: fg3,
          fontSize: 13,
          fontWeight: FontWeight.w400,
          letterSpacing: 1.5,
        ),
        // 연월 (15px)
        bodyMedium: TextStyle(
          color: fg2,
          fontSize: 15,
          fontWeight: FontWeight.w400,
        ),
        // 말씀 텍스트 (기본 16px — 사용자 설정으로 변경됨)
        bodyLarge: TextStyle(
          color: fg,
          fontSize: 16,
          fontWeight: FontWeight.w400,
          height: 1.85,
        ),
        // 출처 텍스트
        bodySmall: TextStyle(
          color: fg3,
          fontSize: 12,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

// ── 테마 목록 ─────────────────────────────────────────────
// 새 테마 추가 = 여기에 AppThemeData 하나 추가하면 끝
const Map<AppThemeId, AppThemeData> kAppThemes = {
  AppThemeId.light: AppThemeData(
    id: AppThemeId.light,
    label: '밝음',
    bg: Color(0xFFFAF9F6),
    fg: Color(0xFF1A1A18),
    fg2: Color(0xFF888780),
    fg3: Color(0xFFB4B2A9),
    swatchBorder: Color(0xFFD3D1C7),
    brightness: Brightness.light,
  ),

  AppThemeId.dark: AppThemeData(
    id: AppThemeId.dark,
    label: '어두움',
    bg: Color(0xFF141412),
    fg: Color(0xFFF1EFE8),
    fg2: Color(0xFF888780),
    fg3: Color(0xFF5F5E5A),
    swatchBorder: Color(0xFF2C2C2A),
    brightness: Brightness.dark,
  ),

  AppThemeId.green: AppThemeData(
    id: AppThemeId.green,
    label: '초록',
    bg: Color(0xFFEAF3DE),
    fg: Color(0xFF173404),
    fg2: Color(0xFF3B6D11),
    fg3: Color(0xFF639922),
    swatchBorder: Color(0xFFC0DD97),
    brightness: Brightness.light,
  ),

  // ── 나중에 테마 추가 예시 ──────────────────────────────
  // AppThemeId.sunset: AppThemeData(
  //   id: AppThemeId.sunset,
  //   label: '선셋',
  //   bg: Color(0xFFFFF5F0),
  //   fg: Color(0xFF4A1B0C),
  //   fg2: Color(0xFF993C1D),
  //   fg3: Color(0xFFD85A30),
  //   swatchBorder: Color(0xFFF5C4B3),
  //   brightness: Brightness.light,
  // ),
};
