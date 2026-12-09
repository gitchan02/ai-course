import 'package:flutter_test/flutter_test.dart';
import 'package:battery_alarm/battery_calc.dart';

void main() {
  final baseTime = DateTime(2026, 1, 1, 9, 0);
  DateTime at(int minutes) => baseTime.add(Duration(minutes: minutes));

  test('기록 1개 → 계산 중', () {
    final result = estimate([BatteryRecord(at(0), 80)], isCharging: false);
    expect(result.status, EstimateStatus.calculating);
  });

  test('0분 80%, 10분 78% → 1분당 0.2%, 390분', () {
    final result = estimate(
      [BatteryRecord(at(0), 80), BatteryRecord(at(10), 78)],
      isCharging: false,
    );
    expect(result.status, EstimateStatus.ready);
    expect(result.ratePerMinute, closeTo(0.2, 0.0001));
    expect(result.minutesLeft, 390);
  });

  test('0분 50%, 15분 50% → 계산 중', () {
    final result = estimate(
      [BatteryRecord(at(0), 50), BatteryRecord(at(15), 50)],
      isCharging: false,
    );
    expect(result.status, EstimateStatus.calculating);
  });

  test('충전 중 → 충전 중', () {
    final result = estimate(
      [BatteryRecord(at(0), 80), BatteryRecord(at(10), 78)],
      isCharging: true,
    );
    expect(result.status, EstimateStatus.charging);
  });
}
