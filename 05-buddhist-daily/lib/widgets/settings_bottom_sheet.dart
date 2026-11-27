// lib/widgets/settings_bottom_sheet.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/settings_provider.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';

class SettingsBottomSheet extends ConsumerWidget {
  const SettingsBottomSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme    = ref.watch(currentThemeProvider);
    final settings = ref.watch(settingsProvider).valueOrNull
                  ?? const AppSettings();

    return Container(
      decoration: BoxDecoration(
        color: theme.bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(color: theme.fg3.withOpacity(0.15), width: 0.5),
        ),
      ),
      padding: EdgeInsets.only(
        left: 24, right: 24,
        // viewInsets.bottom = 키보드 높이
        // padding.bottom    = 홈 인디케이터 (iPhone X 이상, 갤럭시 제스처 바)
        bottom: MediaQuery.of(context).viewInsets.bottom +
                MediaQuery.of(context).padding.bottom +
                32,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 14),
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: theme.fg3.withOpacity(0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // ── THEME ────────────────────────────────────
          _SectionLabel('분위기', theme),
          const SizedBox(height: 10),
          Row(
            children: kAppThemes.values.toList().asMap().entries.map((entry) {
              final i = entry.key;
              final t = entry.value;
              return [
                if (i != 0) const SizedBox(width: 8),
                Expanded(
                  child: _ThemePill(
                    themeData: t,
                    isActive: settings.themeId == t.id,
                    currentTheme: theme,
                    onTap: () => ref.read(settingsProvider.notifier).setTheme(t.id),
                  ),
                ),
              ];
            }).expand((e) => e).toList(),
          ),

          const SizedBox(height: 24),

          // ── FONT ────────────────────────────────────
          _SectionLabel('글씨체', theme),
          const SizedBox(height: 10),
          Row(
            children: [
              _FontBtn(label: '고딕', value: 'default', fontFamily: null,                  settings: settings, theme: theme, ref: ref),
              const SizedBox(width: 8),
              _FontBtn(label: '명조', value: 'myungjo', fontFamily: 'MapoFlowerIslandA',   settings: settings, theme: theme, ref: ref),
              const SizedBox(width: 8),
              _FontBtn(label: '전자', value: 'pixel',   fontFamily: 'MulmaruMono',      settings: settings, theme: theme, ref: ref),
            ],
          ),

          const SizedBox(height: 24),

          // ── 글자 크기 ────────────────────────────────
          _SectionLabel('글자 크기 · 줄 간격', theme),
          const SizedBox(height: 12),

          _SliderRow(
            label: '크기',
            value: settings.fontSize,
            min: 13, max: 22,
            display: '${settings.fontSize.round()}px',
            theme: theme,
            onChanged: (v) => ref.read(settingsProvider.notifier).setFontSize(v),
          ),

          const SizedBox(height: 12),

          _SliderRow(
            label: '줄 간격',
            value: settings.lineHeight,
            min: 1.3, max: 2,
            display: settings.lineHeight.toStringAsFixed(2),
            theme: theme,
            onChanged: (v) => ref.read(settingsProvider.notifier).setLineHeight(v),
          ),

          const SizedBox(height: 24),

          // ── 알림 ────────────────────────────────────
          _SectionLabel('알림', theme),
          const SizedBox(height: 10),
          _NotifRow(settings: settings, theme: theme, ref: ref),
        ],
      ),
    );
  }
}

// ── 섹션 레이블 ───────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String text;
  final AppThemeData theme;
  const _SectionLabel(this.text, this.theme);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: theme.fg3,
        fontSize: 10,
        fontWeight: FontWeight.w500,
        letterSpacing: 1.2,
      ),
    );
  }
}

// ── 테마 선택 pill ────────────────────────────────────────
class _ThemePill extends StatelessWidget {
  final AppThemeData themeData;
  final bool isActive;
  final AppThemeData currentTheme;
  final VoidCallback onTap;

  const _ThemePill({
    required this.themeData,
    required this.isActive,
    required this.currentTheme,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive
                ? currentTheme.fg
                : currentTheme.fg3.withOpacity(0.2),
            width: isActive ? 1.0 : 0.5,
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: themeData.bg,
                border: Border.all(
                  color: themeData.swatchBorder,
                  width: 0.5,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              themeData.label,
              style: TextStyle(
                color: currentTheme.fg2,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 폰트 버튼 ─────────────────────────────────────────────
class _FontBtn extends StatelessWidget {
  final String label;
  final String value;
  final String? fontFamily;
  final AppSettings settings;
  final AppThemeData theme;
  final WidgetRef ref;

  const _FontBtn({
    required this.label,
    required this.value,
    required this.fontFamily,
    required this.settings,
    required this.theme,
    required this.ref,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = settings.fontFamily == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => ref.read(settingsProvider.notifier).setFontFamily(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isActive
                  ? theme.fg
                  : theme.fg3.withOpacity(0.2),
              width: isActive ? 1.0 : 0.5,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isActive ? theme.fg : theme.fg2,
              fontSize: 13,
              fontWeight: isActive ? FontWeight.w500 : FontWeight.w400,
              fontFamily: fontFamily,
            ),
          ),
        ),
      ),
    );
  }
}

// ── 슬라이더 행 ───────────────────────────────────────────
class _SliderRow extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final String display;
  final AppThemeData theme;
  final ValueChanged<double> onChanged;

  const _SliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.display,
    required this.theme,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(color: theme.fg2, fontSize: 13)),
            Text(display, style: TextStyle(color: theme.fg3, fontSize: 12)),
          ],
        ),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: theme.fg,
            inactiveTrackColor: theme.fg3.withOpacity(0.2),
            thumbColor: theme.fg,
            overlayColor: theme.fg.withOpacity(0.1),
            trackHeight: 2,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
          ),
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

// ── 드럼롤 시간 피커 ──────────────────────────────────────
class _DrumTimePicker extends StatefulWidget {
  final int initialHour;
  final int initialMinute;
  final AppThemeData theme;

  const _DrumTimePicker({
    required this.initialHour,
    required this.initialMinute,
    required this.theme,
  });

  @override
  State<_DrumTimePicker> createState() => _DrumTimePickerState();
}

class _DrumTimePickerState extends State<_DrumTimePicker> {
  late FixedExtentScrollController _hourCtrl;
  late FixedExtentScrollController _minCtrl;
  late int _hour;
  late int _minute;

  static const double _itemH = 48.0;
  static const int _visibleItems = 5;

  @override
  void initState() {
    super.initState();
    _hour   = widget.initialHour;
    _minute = (widget.initialMinute ~/ 10) * 10;
    _hourCtrl = FixedExtentScrollController(initialItem: _hour);
    _minCtrl  = FixedExtentScrollController(initialItem: _minute ~/ 10);
  }

  @override
  void dispose() {
    _hourCtrl.dispose();
    _minCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final totalH = _itemH * _visibleItems;

    return Container(
      decoration: BoxDecoration(
        color: theme.bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(color: theme.fg3.withOpacity(0.15), width: 0.5),
        ),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).padding.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.symmetric(vertical: 14),
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: theme.fg3.withOpacity(0.4),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // 라벨
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              '알림 시간',
              style: TextStyle(
                color: theme.fg3,
                fontSize: 10,
                fontWeight: FontWeight.w500,
                letterSpacing: 1.2,
              ),
            ),
          ),

          // 드럼롤 영역
          SizedBox(
            height: totalH,
            child: Stack(
              children: [
                // 선택 영역 하이라이트
                Positioned(
                  top: _itemH * 2,
                  left: 0, right: 0,
                  child: Container(
                    height: _itemH,
                    decoration: BoxDecoration(
                      border: Border(
                        top:    BorderSide(color: theme.fg3.withOpacity(0.2), width: 0.5),
                        bottom: BorderSide(color: theme.fg3.withOpacity(0.2), width: 0.5),
                      ),
                    ),
                  ),
                ),

                // 휠 두 개 + 구분자
                Row(
                  children: [
                    // 시(hour)
                    Expanded(
                      child: ListWheelScrollView.useDelegate(
                        controller: _hourCtrl,
                        itemExtent: _itemH,
                        physics: const FixedExtentScrollPhysics(),
                        perspective: 0.003,
                        diameterRatio: 2.5,
                        onSelectedItemChanged: (i) => setState(() => _hour = i),
                        childDelegate: ListWheelChildBuilderDelegate(
                          builder: (_, i) {
                            if (i < 0 || i > 23) return null;
                            final selected = i == _hour;
                            return Center(
                              child: Text(
                                i.toString().padLeft(2, '0'),
                                style: TextStyle(
                                  color: selected ? theme.fg : theme.fg3.withOpacity(0.4),
                                  fontSize: selected ? 28 : 22,
                                  fontWeight: selected ? FontWeight.w500 : FontWeight.w300,
                                ),
                              ),
                            );
                          },
                          childCount: 24,
                        ),
                      ),
                    ),

                    // 구분자
                    Text(
                      ':',
                      style: TextStyle(
                        color: theme.fg,
                        fontSize: 28,
                        fontWeight: FontWeight.w300,
                      ),
                    ),

                    // 분(minute)
                    Expanded(
                      child: ListWheelScrollView.useDelegate(
                        controller: _minCtrl,
                        itemExtent: _itemH,
                        physics: const FixedExtentScrollPhysics(),
                        perspective: 0.003,
                        diameterRatio: 2.5,
                        onSelectedItemChanged: (i) => setState(() => _minute = i * 10),
                        childDelegate: ListWheelChildBuilderDelegate(
                          builder: (_, i) {
                            if (i < 0 || i > 5) return null;
                            final selected = i * 10 == _minute;
                            return Center(
                              child: Text(
                                (i * 10).toString().padLeft(2, '0'),
                                style: TextStyle(
                                  color: selected ? theme.fg : theme.fg3.withOpacity(0.4),
                                  fontSize: selected ? 28 : 22,
                                  fontWeight: selected ? FontWeight.w500 : FontWeight.w300,
                                ),
                              ),
                            );
                          },
                          childCount: 6,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // 확인 버튼
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: GestureDetector(
              onTap: () => Navigator.pop(
                context,
                TimeOfDay(hour: _hour, minute: _minute),
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: theme.fg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '확인',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: theme.bg,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── 알림 행 ───────────────────────────────────────────────
class _NotifRow extends StatelessWidget {
  final AppSettings settings;
  final AppThemeData theme;
  final WidgetRef ref;

  const _NotifRow({
    required this.settings,
    required this.theme,
    required this.ref,
  });

  String get _timeLabel {
    final h = settings.notifHour.toString().padLeft(2, '0');
    final m = settings.notifMinute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _toggleNotif(BuildContext context) async {
    if (!settings.notifOn) {
      // 켜기: 권한 요청 후 예약
      await NotificationService.requestPermission();
      await NotificationService.scheduleDailyNotification(
        hour: settings.notifHour,
        minute: settings.notifMinute,
      );
      await ref.read(settingsProvider.notifier).setNotif(on: true);
    } else {
      // 끄기
      await NotificationService.cancelAll();
      await ref.read(settingsProvider.notifier).setNotif(on: false);
    }
  }

  Future<void> _pickTime(BuildContext context) async {
    final picked = await showModalBottomSheet<TimeOfDay>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _DrumTimePicker(
        initialHour: settings.notifHour,
        initialMinute: settings.notifMinute,
        theme: theme,
      ),
    );
    if (picked == null) return;
    await ref.read(settingsProvider.notifier).setNotif(
      on: settings.notifOn,
      hour: picked.hour,
      minute: picked.minute,
    );
    if (settings.notifOn) {
      await NotificationService.scheduleDailyNotification(
        hour: picked.hour,
        minute: picked.minute,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.fg3.withOpacity(0.2),
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 시간 선택
          GestureDetector(
            onTap: () => _pickTime(context),
            child: Row(
              children: [
                Text(
                  '매일 아침',
                  style: TextStyle(color: theme.fg2, fontSize: 13),
                ),
                const SizedBox(width: 8),
                Text(
                  _timeLabel,
                  style: TextStyle(
                    color: theme.fg,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 4),
                Text('›', style: TextStyle(color: theme.fg3, fontSize: 14)),
              ],
            ),
          ),
          // 토글
          GestureDetector(
            onTap: () => _toggleNotif(context),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 44,
              height: 26,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(13),
                color: settings.notifOn
                    ? theme.fg
                    : theme.fg3.withOpacity(0.3),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 200),
                alignment: settings.notifOn
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.all(3),
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.bg,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
