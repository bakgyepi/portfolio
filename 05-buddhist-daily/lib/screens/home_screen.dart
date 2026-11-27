// lib/screens/home_screen.dart

import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../data/quotes.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/settings_bottom_sheet.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _contentKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final theme    = ref.watch(currentThemeProvider);
    final settings = ref.watch(settingsProvider).valueOrNull
                  ?? const AppSettings();

    final now   = DateTime.now();
    final quote = getQuoteForDate(now);

    final fontFamily = switch (settings.fontFamily) {
      'myungjo' => 'MapoFlowerIslandA',
      'pixel'   => 'MulmaruMono',
      _         => null,
    };

    return Scaffold(
      backgroundColor: theme.bg,
      body: SafeArea(
        child: Stack(
          children: [
            // ── 캡처 대상: 날짜 + 문구 영역 ──────────────
            Positioned.fill(
              child: RepaintBoundary(
                key: _contentKey,
                child: Container(
                  color: theme.bg,
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 72),

                      // 요일
                      Text(
                        DateFormat('EEEE', 'ko_KR').format(now).toUpperCase(),
                        style: TextStyle(
                          color: theme.fg3,
                          fontSize: 13,
                          letterSpacing: 2.0,
                          fontWeight: FontWeight.w400,
                        ),
                      ),

                      // 날짜 숫자
                      Text(
                        now.day.toString().padLeft(2, '0'),
                        style: TextStyle(
                          color: theme.fg,
                          fontSize: 96,
                          fontWeight: FontWeight.w300,
                          letterSpacing: -4,
                          height: 1,
                          fontFamily: 'GravitasOne',
                        ),
                      ),

                      // 연월
                      Text(
                        DateFormat('MMMM yyyy', 'ko_KR').format(now),
                        style: TextStyle(
                          color: theme.fg2,
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                        ),
                      ),

                      const SizedBox(height: 48),

                      Container(width: 32, height: 0.5),

                      const SizedBox(height: 32),

                      // 말씀
                      _NotebookQuote(
                        text: quote.text,
                        source: quote.source,
                        fontSize: settings.fontSize,
                        lineHeight: settings.lineHeight,
                        textColor: theme.fg,
                        sourceColor: theme.fg3,
                        lineColor: theme.fg3,
                        fontFamily: fontFamily,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ── 공유 버튼 ─────────────────────────────────
            Positioned(
              top: 16,
              right: 56,
              child: _ShareButton(theme: theme, contentKey: _contentKey),
            ),

            // ── 메뉴 버튼 ─────────────────────────────────
            Positioned(
              top: 16,
              right: 16,
              child: _MenuButton(theme: theme),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 공유 버튼 ─────────────────────────────────────────────
class _ShareButton extends StatefulWidget {
  final AppThemeData theme;
  final GlobalKey contentKey;
  const _ShareButton({required this.theme, required this.contentKey});

  @override
  State<_ShareButton> createState() => _ShareButtonState();
}

class _ShareButtonState extends State<_ShareButton> {
  bool _sharing = false;

  Future<void> _share() async {
    if (_sharing) return;
    setState(() => _sharing = true);

    try {
      final boundary = widget.contentKey.currentContext!
          .findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3.0);

      // 알파 채널 제거: 테마 배경색으로 채운 불투명 캔버스에 그려서 재인코딩
      final recorder = ui.PictureRecorder();
      final canvas   = ui.Canvas(recorder);
      canvas.drawRect(
        ui.Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        ui.Paint()..color = widget.theme.bg,
      );
      canvas.drawImage(image, ui.Offset.zero, ui.Paint());
      final opaqueImage = await recorder.endRecording()
          .toImage(image.width, image.height);

      final byteData = await opaqueImage.toByteData(format: ui.ImageByteFormat.png);
      final bytes    = byteData!.buffer.asUint8List();

      final file = File('${Directory.systemTemp.path}/buddhist_daily_share.png');
      await file.writeAsBytes(bytes);

      await Share.shareXFiles([XFile(file.path)]);
    } catch (_) {
      // 캡처 실패 시 무시
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _share,
      child: Container(
        width: 36,
        height: 36,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.transparent,
        ),
        child: _sharing
            ? SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 1.5,
                  color: widget.theme.fg2,
                ),
              )
            : Icon(
                Icons.ios_share_rounded,
                color: widget.theme.fg2,
                size: 20,
              ),
      ),
    );
  }
}

// ── 메뉴 버튼 ─────────────────────────────────────────────
class _MenuButton extends StatelessWidget {
  final AppThemeData theme;
  const _MenuButton({required this.theme});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _openSettings(context),
      child: Container(
        width: 36,
        height: 36,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.transparent,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (_) => Container(
            width: 4,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.fg2,
            ),
          )),
        ),
      ),
    );
  }

  void _openSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const SettingsBottomSheet(),
    );
  }
}

// ── 공책 밑줄 + 말씀 + 출처 ──────────────────────────────────
class _NotebookQuote extends StatelessWidget {
  final String text;
  final String source;
  final double fontSize;
  final double lineHeight;
  final Color textColor;
  final Color sourceColor;
  final Color lineColor;
  final String? fontFamily;

  const _NotebookQuote({
    required this.text,
    required this.source,
    required this.fontSize,
    required this.lineHeight,
    required this.textColor,
    required this.sourceColor,
    required this.lineColor,
    required this.fontFamily,
  });

  @override
  Widget build(BuildContext context) {
    final lineSpacing = fontSize * lineHeight;
    final totalHeight = lineSpacing * 8;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: double.infinity,
          height: totalHeight,
          child: Stack(
            children: [
              CustomPaint(
                size: Size(double.infinity, totalHeight),
                painter: _NotebookLinePainter(
                  lineCount: 8,
                  lineSpacing: lineSpacing,
                  lineColor: lineColor,
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: textColor,
                    fontSize: fontSize,
                    fontWeight: FontWeight.w400,
                    height: lineHeight,
                    fontFamily: fontFamily,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          '$source',
          style: TextStyle(
            color: sourceColor,
            fontSize: 12,
            letterSpacing: 0.8,
          ),
        ),
      ],
    );
  }
}

class _NotebookLinePainter extends CustomPainter {
  final int lineCount;
  final double lineSpacing;
  final Color lineColor;

  const _NotebookLinePainter({
    required this.lineCount,
    required this.lineSpacing,
    required this.lineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor.withOpacity(0.25)
      ..strokeWidth = 0.5;

    for (int i = 1; i <= lineCount; i++) {
      final y = lineSpacing * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_NotebookLinePainter old) =>
      old.lineSpacing != lineSpacing || old.lineColor != lineColor;
}
