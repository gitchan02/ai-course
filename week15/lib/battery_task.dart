import 'package:battery_plus/battery_plus.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'battery_calc.dart';

class BatteryTaskHandler extends TaskHandler {
  final Battery _battery = Battery();
  final List<BatteryRecord> _records = [];
  final Set<int> _notifiedThresholds = {};
  final List<int> _thresholds = [50, 30, 20, 10, 5];
  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();
  final AndroidNotificationChannel _warningChannel = const AndroidNotificationChannel(
    'battery_warning',
    '배터리 경고',
    description: '배터리 임계값 도달 시 알림',
    importance: Importance.high,
    playSound: true,
  );

  Future<void> _update() async {
    final level = await _battery.batteryLevel;
      final state = await _battery.batteryState;
      final isCharging = [BatteryState.charging, BatteryState.full, BatteryState.connectedNotCharging].contains(state);

    if (isCharging) {
      _records.clear();
      _notifiedThresholds.clear();
    } else {
      _records.add(BatteryRecord(DateTime.now(), level));
    }

    final result = estimate(_records, isCharging: isCharging);
    String title = "";
    String content = "";

    if (isCharging) {
      title = "충전 중";
      content = "배터리가 충전되고 있습니다.";
    } else {
      int? lowestThresholdHit;
      for (final t in _thresholds) {
        if (level <= t && !_notifiedThresholds.contains(t)) {
          if (lowestThresholdHit == null || t < lowestThresholdHit!) {
            lowestThresholdHit = t;
          }
        }
      }

      if (lowestThresholdHit != null) {
        for (final t in _thresholds) {
          if (level <= t) _notifiedThresholds.add(t);
        }
        const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
          'battery_warning',
          '배터리 경고',
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
        );
        await _notificationsPlugin.show(
          lowestThresholdHit,
          "배터리 ${lowestThresholdHit}% 이하",
          "배터리 잔량이 매우 낮습니다!",
          const NotificationDetails(android: androidDetails),
        );
        title = "⚠️ 배터리 경고: $lowestThresholdHit% 미만!";
      } else {
        if (result.status == EstimateStatus.ready) {
          title = "약 ${result.minutesLeft}분 후 방전 예상";
        } else if (result.status == EstimateStatus.calculating) {
          title = "계산 중";
        } else {
          title = "배터리 상태";
        }
      }

      if (result.status == EstimateStatus.ready && result.ratePerMinute != null && result.minutesLeft != null) {
        content = "1분당 ${result.ratePerMinute!.toStringAsFixed(2)}% 감소, 약 ${result.minutesLeft}분 후 방전 예상";
      } else if (result.status == EstimateStatus.calculating) {
        content = "데이터를 수집하여 방전 시간을 계산 중입니다...";
      } else {
        content = "현재 잔량: $level%";
      }
    }

    FlutterForegroundTask.updateService(
      notificationTitle: title,
      notificationText: content,
    );
  }

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    const initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initializationSettings = InitializationSettings(android: initializationSettingsAndroid);
    await _notificationsPlugin.initialize(initializationSettings);
    await _notificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(_warningChannel);
    await _update();
  }

  @override
  void onRepeatEvent(DateTime timestamp) => _update();

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {}
}
