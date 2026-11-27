// lib/services/widget_service.dart

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/quotes.dart';
import '../theme/app_theme.dart';

class WidgetService {
  static const _appGroupId    = 'group.com.hw.buddhistDaily';
  static const _iOSWidgetName = 'BuddhistDailyWidget';

  static Future<void> init() async {
    if (kIsWeb) return;
    await HomeWidget.setAppGroupId(_appGroupId);
  }

  static Future<void> update() async {
    if (kIsWeb) return;

    final now   = DateTime.now();
    final quote = getQuoteForDate(now);

    final day       = now.day.toString();
    final yearMonth = DateFormat('yyyy년 MM월').format(now);

    // 현재 테마 읽기
    final prefs    = await SharedPreferences.getInstance();
    final themeStr = prefs.getString('theme_id') ?? 'light';
    final themeId  = AppThemeId.values.firstWhere(
      (e) => e.name == themeStr,
      orElse: () => AppThemeId.light,
    );
    final theme = kAppThemes[themeId]!;

    await HomeWidget.saveWidgetData<String>('quote_text',      quote.text);
    await HomeWidget.saveWidgetData<String>('quote_source',    quote.source);
    await HomeWidget.saveWidgetData<String>('date_day',        day);
    await HomeWidget.saveWidgetData<String>('date_year_month', yearMonth);
    await HomeWidget.saveWidgetData<String>('theme_bg',        _hex(theme.bg));
    await HomeWidget.saveWidgetData<String>('theme_fg',        _hex(theme.fg));
    await HomeWidget.saveWidgetData<String>('theme_fg2',       _hex(theme.fg2));
    await HomeWidget.saveWidgetData<String>('theme_fg3',       _hex(theme.fg3));

    await HomeWidget.updateWidget(iOSName: _iOSWidgetName);
  }

  static String _hex(Color color) =>
      color.value.toRadixString(16).substring(2).toUpperCase(); // RRGGBB
}
