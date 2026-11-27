// lib/providers/settings_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../services/widget_service.dart';

// ── SharedPreferences 키 ──────────────────────────────────
const _kTheme    = 'theme_id';
const _kFont     = 'font_family';
const _kFontSize = 'font_size';
const _kLineH    = 'line_height';
const _kNotifOn  = 'notif_on';
const _kNotifH   = 'notif_hour';
const _kNotifM   = 'notif_minute';

// ── 설정 모델 ─────────────────────────────────────────────
class AppSettings {
  final AppThemeId themeId;
  final String fontFamily;
  final double fontSize;
  final double lineHeight;
  final bool notifOn;
  final int notifHour;
  final int notifMinute;

  const AppSettings({
    this.themeId    = AppThemeId.light,
    this.fontFamily = 'default',
    this.fontSize   = 16.0,
    this.lineHeight = 1.85,
    this.notifOn    = false,
    this.notifHour  = 7,
    this.notifMinute = 0,
  });

  AppSettings copyWith({
    AppThemeId? themeId,
    String? fontFamily,
    double? fontSize,
    double? lineHeight,
    bool? notifOn,
    int? notifHour,
    int? notifMinute,
  }) {
    return AppSettings(
      themeId:     themeId     ?? this.themeId,
      fontFamily:  fontFamily  ?? this.fontFamily,
      fontSize:    fontSize    ?? this.fontSize,
      lineHeight:  lineHeight  ?? this.lineHeight,
      notifOn:     notifOn     ?? this.notifOn,
      notifHour:   notifHour   ?? this.notifHour,
      notifMinute: notifMinute ?? this.notifMinute,
    );
  }
}

// ── Notifier ──────────────────────────────────────────────
class SettingsNotifier extends AsyncNotifier<AppSettings> {
  late SharedPreferences _prefs;

  @override
  Future<AppSettings> build() async {
    _prefs = await SharedPreferences.getInstance();
    return _load();
  }

  AppSettings _load() {
    final themeStr = _prefs.getString(_kTheme) ?? 'light';
    final themeId = AppThemeId.values.firstWhere(
      (e) => e.name == themeStr,
      orElse: () => AppThemeId.light,
    );
    return AppSettings(
      themeId:     themeId,
      fontFamily:  _prefs.getString(_kFont)     ?? 'default',
      fontSize:    _prefs.getDouble(_kFontSize) ?? 16.0,
      lineHeight:  _prefs.getDouble(_kLineH)    ?? 1.85,
      notifOn:     _prefs.getBool(_kNotifOn)    ?? false,
      notifHour:   _prefs.getInt(_kNotifH)      ?? 7,
      notifMinute: _prefs.getInt(_kNotifM)      ?? 0,
    );
  }

  Future<void> setTheme(AppThemeId id) async {
    await _prefs.setString(_kTheme, id.name);
    state = AsyncData(state.value!.copyWith(themeId: id));
    await WidgetService.update();
  }

  Future<void> setFontFamily(String font) async {
    await _prefs.setString(_kFont, font);
    state = AsyncData(state.value!.copyWith(fontFamily: font));
  }

  Future<void> setFontSize(double size) async {
    await _prefs.setDouble(_kFontSize, size);
    state = AsyncData(state.value!.copyWith(fontSize: size));
  }

  Future<void> setLineHeight(double lh) async {
    await _prefs.setDouble(_kLineH, lh);
    state = AsyncData(state.value!.copyWith(lineHeight: lh));
  }

  Future<void> setNotif({required bool on, int? hour, int? minute}) async {
    await _prefs.setBool(_kNotifOn, on);
    if (hour != null)   await _prefs.setInt(_kNotifH, hour);
    if (minute != null) await _prefs.setInt(_kNotifM, minute);
    state = AsyncData(state.value!.copyWith(
      notifOn: on,
      notifHour: hour,
      notifMinute: minute,
    ));
  }
}

// ── Provider ──────────────────────────────────────────────
final settingsProvider =
    AsyncNotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);

// 편의용 — 현재 테마 데이터 바로 꺼내기
final currentThemeProvider = Provider<AppThemeData>((ref) {
  final settings = ref.watch(settingsProvider).valueOrNull;
  final id = settings?.themeId ?? AppThemeId.light;
  return kAppThemes[id]!;
});
