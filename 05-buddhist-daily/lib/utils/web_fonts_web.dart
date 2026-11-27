// lib/utils/web_fonts_web.dart
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:typed_data';
import 'package:flutter/services.dart';

Future<void> loadWebFonts() async {
  await Future.wait([
    _loadFont(
      'MapoFlowerIslandA',
      'https://cdn.jsdelivr.net/gh/projectnoonnu/noonfonts_2001@1.1/MapoFlowerIslandA.woff',
    ),
    // MulmaruMono는 assets에서 Flutter가 자동 로드
  ]);
}

Future<void> _loadFont(String family, String url) async {
  final request = await html.HttpRequest.request(url, responseType: 'arraybuffer');
  final buffer = request.response as ByteBuffer;
  final loader = FontLoader(family)
    ..addFont(Future.value(buffer.asByteData()));
  await loader.load();
}
