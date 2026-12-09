class BatteryRecord {
  final DateTime time;
  final int level;
  BatteryRecord(this.time, this.level);
}

enum EstimateStatus { calculating, charging, ready }

class BatteryEstimate {
  final EstimateStatus status;
  final double? ratePerMinute;
  final int? minutesLeft;

  BatteryEstimate({required this.status, this.ratePerMinute, this.minutesLeft});
}

BatteryEstimate estimate(List<BatteryRecord> records, {required bool isCharging}) {
  if (isCharging) {
    return BatteryEstimate(status: EstimateStatus.charging);
  }

  if (records.length < 2) {
    return BatteryEstimate(status: EstimateStatus.calculating);
  }

  final sortedRecords = records.toList()..sort((a, b) => a.time.compareTo(b.time));
  final newestTime = sortedRecords.last.time;
  final recentRecords = sortedRecords.where((r) => newestTime.difference(r.time).inSeconds <= 30 * 60).toList();

  if (recentRecords.length < 2) {
    return BatteryEstimate(status: EstimateStatus.calculating);
  }

  final oldest = recentRecords.first;
  final newest = recentRecords.last;

  final diffMinutes = newest.time.difference(oldest.time).inSeconds / 60.0;

  if (diffMinutes <= 0) {
    return BatteryEstimate(status: EstimateStatus.calculating);
  }

  final ratePerMinute = (oldest.level - newest.level) / diffMinutes;

  if (ratePerMinute <= 0) {
    return BatteryEstimate(status: EstimateStatus.calculating);
  }

  final minutesLeft = (newest.level / ratePerMinute).floor();

  return BatteryEstimate(
    status: EstimateStatus.ready,
    ratePerMinute: ratePerMinute,
    minutesLeft: minutesLeft,
  );
}
