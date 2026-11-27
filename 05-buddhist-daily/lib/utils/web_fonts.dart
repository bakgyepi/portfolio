// lib/utils/web_fonts.dart
// 플랫폼에 따라 웹 구현 또는 스텁을 선택
export 'web_fonts_stub.dart'
    if (dart.library.html) 'web_fonts_web.dart';
