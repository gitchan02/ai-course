 import 'package:flutter_foreground_task/flutter_foreground_task.dart';
 import 'battery_task.dart';
 
 @pragma('vm:entry-point')
 void startCallback() {
   FlutterForegroundTask.setTaskHandler(BatteryTaskHandler());
 }
 
 Future<void> startBatteryService() async {
   if (await FlutterForegroundTask.checkNotificationPermission() != NotificationPermission.granted) {
     await FlutterForegroundTask.requestNotificationPermission();
   }
 
   if (!(await FlutterForegroundTask.isIgnoringBatteryOptimizations)) {
     await FlutterForegroundTask.requestIgnoreBatteryOptimization();
   }
 
   FlutterForegroundTask.init(
     androidNotificationOptions: AndroidNotificationOptions(
       channelId: 'battery_estimate',
       channelName: '방전 예상',
       onlyAlertOnce: true,
     ),
     iosNotificationOptions: const IOSNotificationOptions(),
     foregroundTaskOptions: ForegroundTaskOptions(
       eventAction: ForegroundTaskEventAction.repeat(60000),
       allowWakeLock: true,
     ),
   );
 
   if (await FlutterForegroundTask.isRunningService) return;
 
   await FlutterForegroundTask.startService(
     serviceTypes: [ForegroundServiceTypes.specialUse],
     notificationTitle: '계산 중',
     notificationText: '잔량 기록을 모으는 중',
     callback: startCallback,
   );
 }