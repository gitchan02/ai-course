import 'dart:async';

import 'package:battery_plus/battery_plus.dart';
import 'package:flutter/material.dart';

import 'battery_calc.dart';
import 'battery_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Battery Alarm',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Battery Status'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final Battery _battery = Battery();
  final List<BatteryRecord> _records = [];
  int? _batteryLevel;
  BatteryState? _batteryState;
  Timer? _timer;
  Timer? _recordTimer;
  StreamSubscription<BatteryState>? _subscription;

  bool get _isCharging =>
      _batteryState == BatteryState.charging ||
      _batteryState == BatteryState.full ||
      _batteryState == BatteryState.connectedNotCharging;

  @override
  void initState() {
    super.initState();
    _initBattery();
  }

  void _initBattery() async {
    await _updateBatteryLevel();
    await _addRecord();

    _subscription = _battery.onBatteryStateChanged.listen((BatteryState state) {
      if (!mounted) return;
      setState(() {
        _batteryState = state;
      });
      _updateBatteryLevel();
      _addRecord();
    });

    _timer = Timer.periodic(const Duration(seconds: 10), (timer) {
      _updateBatteryLevel();
    });

    _recordTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      _addRecord();
    });
  }

  Future<void> _updateBatteryLevel() async {
    final level = await _battery.batteryLevel;
    if (!mounted) return;
    setState(() {
      _batteryLevel = level;
    });
  }

  Future<void> _addRecord() async {
    final level = await _battery.batteryLevel;
    if (!mounted) return;
    setState(() {
      if (_isCharging) {
        _records.clear();
      } else {
        _records.add(BatteryRecord(DateTime.now(), level));
      }
    });
    await startBatteryService();
  }

  String _getBatteryStateString(BatteryState? state) {
    if (state == null) return "알 수 없음";
    switch (state) {
      case BatteryState.charging:
      case BatteryState.full:
      case BatteryState.connectedNotCharging:
        return "충전 중";
      case BatteryState.discharging:
        return "사용 중";
      default:
        return "알 수 없음";
    }
  }

  List<String> _estimateLines() {
    final result = estimate(_records, isCharging: _isCharging);
    switch (result.status) {
      case EstimateStatus.ready:
        return [
          '1분당 ${result.ratePerMinute!.toStringAsFixed(2)}% 감소',
          '약 ${result.minutesLeft}분 후 방전 예상',
        ];
      case EstimateStatus.calculating:
        return ['계산 중'];
      case EstimateStatus.charging:
        return ['충전 중'];
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _recordTimer?.cancel();
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${_batteryLevel ?? "--"}%',
              style: const TextStyle(fontSize: 64, fontWeight: FontWeight.bold),
            ),
            Text(
              _getBatteryStateString(_batteryState),
              style: const TextStyle(fontSize: 24),
            ),
            const SizedBox(height: 24),
            for (final line in _estimateLines())
              Text(line, style: const TextStyle(fontSize: 20)),
          ],
        ),
      ),
    );
  }
}
