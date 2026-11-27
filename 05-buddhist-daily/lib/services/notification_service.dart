// lib/services/notification_service.dart

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    if (kIsWeb) return;

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iOS = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: iOS),
    );
  }

  /// 권한 요청 (iOS)
  static Future<bool> requestPermission() async {
    if (kIsWeb) return false;
    final iOS = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    final granted = await iOS?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );
    return granted ?? false;
  }

  /// 매일 특정 시간에 알림 예약
  static Future<void> scheduleDailyNotification({
    required int hour,
    required int minute,
  }) async {
    if (kIsWeb) return;

    await _plugin.cancelAll();

    const androidDetails = AndroidNotificationDetails(
      'daily_quote',
      '오늘의 법구',
      channelDescription: '매일 아침 부처님 말씀을 전합니다',
      importance: Importance.high,
      priority: Priority.high,
    );
    const iOSDetails = DarwinNotificationDetails();
    const details = NotificationDetails(
      android: androidDetails,
      iOS: iOSDetails,
    );

    await _plugin.periodicallyShow(
      0,
      '오늘의 법구 📿',
      '오늘의 말씀이 도착했습니다',
      RepeatInterval.daily,
      details,
    );
  }

  /// 알림 취소
  static Future<void> cancelAll() async {
    if (kIsWeb) return;
    await _plugin.cancelAll();
  }
}
