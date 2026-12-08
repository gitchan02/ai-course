# 진행 과정

단계별로 진행하면서 생긴 문제와 해결 방법을 적는다. 기획은 [plan.md](plan.md), 테스트 결과는 [test.md](test.md)에 있다.

## 1단계. 현재 잔량 화면에 표시

| 생긴 문제 | 해결 |
|---|---|
| Cline(gemma4)이 `lib/main.dart`를 고치다가 40번째 줄에 `StreamSubscription<BatteryState>? _subscriptio`를 반복해서 적고, 그 아래 `initState` 시작 부분을 덮어썼다. `flutter analyze`에서 error 30개가 나왔다 | Cline에 새 작업으로 깨진 줄과 고칠 내용(`_subscription` 필드 선언, `initState`에서 `super.initState()` 호출 뒤 `_initBattery()` 실행)을 정확히 적어 보냈다. 고친 뒤 `flutter analyze` error 0개, `flutter test` 통과를 확인했다 |

## 2단계. 잔량 기록과 남은 시간 계산

| 생긴 문제 | 해결 |
|---|---|
| | |

## 3단계. 알림 칸에 상시 알림

| 생긴 문제 | 해결 |
|---|---|
| | |

## 4단계. 단계 알림 (진동 + 푸시)

| 생긴 문제 | 해결 |
|---|---|
| | |

## 5단계. gemma4 소모 속도 판단

| 생긴 문제 | 해결 |
|---|---|
| | |
