# 진행 과정

단계별로 진행하면서 생긴 문제와 해결 방법을 적는다. 기획은 [plan.md](plan.md), 테스트 결과는 [test.md](test.md)에 있다.

## 1단계. 현재 잔량 화면에 표시

| 생긴 문제 | 해결 |
|---|---|
| Cline(gemma4)이 `lib/main.dart`를 고치다가 40번째 줄에 `StreamSubscription<BatteryState>? _subscriptio`를 반복해서 적고, 그 아래 `initState` 시작 부분을 덮어썼다. `flutter analyze`에서 error 30개가 나왔다 | Cline에 새 작업으로 깨진 줄과 고칠 내용(`_subscription` 필드 선언, `initState`에서 `super.initState()` 호출 뒤 `_initBattery()` 실행)을 정확히 적어 보냈다. 고친 뒤 `flutter analyze` error 0개, `flutter test` 통과를 확인했다 |

## 2단계. 잔량 기록과 남은 시간 계산

기획서에는 "최근 기록"이라고만 적었다. 계산은 최근 30분 기록 중 가장 오래된 기록과 가장 최근 기록을 비교하는 방식으로 정했다.

| 생긴 문제 | 해결 |
|---|---|
| 2단계 전체(계산 파일, 테스트, 화면)를 한 작업으로 시켰더니, Cline이 같은 명령을 5번 연달아 실행해 "6 errors in a row"로 멈췄다. `lib/battery_calc.dart` 31번째 줄이 같은 글자 반복으로 깨졌고, 테스트 파일은 프로젝트에 없는 `package:test`를 import했다. 프롬프트에 없던 `referenceTime` 매개변수도 더했다 | 작업을 둘로 나눴다. 먼저 새 작업으로 계산 파일 전체를 다시 쓰고 테스트 import를 `flutter_test`로 바꾸게 했다. 화면(main.dart)은 다음 작업으로 미뤘다 |
| 계산 파일은 맞게 고쳐졌지만, 테스트 파일에 `expect(result.statu`가 수십 번 반복돼 두 번째 테스트가 통째로 사라졌다 | 테스트 코드 전체를 프롬프트에 넣고 그대로 쓰게 했다. 새 내용은 정확히 들어갔지만 예전의 깨진 내용이 파일 아래에 남아 있어서, 39~63번째 줄을 직접 지웠다. 그 뒤 `flutter analyze` error 0개, `flutter test` 5개 통과 |
| 1단계 포함 세 번 모두, gemma4가 긴 내용을 쓰다가 줄 중간에서 같은 글자를 반복했다 | 작업을 작게 나누고, 깨지면 부분 수정 대신 파일 전체를 다시 쓰게 한다 |
| 화면(main.dart)에 기록과 계산 결과를 넣는 작업을 번호 순서대로 나눠 시켰더니, Cline이 같은 수정을 반복하며 멈추지 않았다. import가 두 번 들어가고, `_records` 선언이 세 번 들어가고, `_recordTimer?.cancel()`이 `switch` 안에 들어가는 등 코드 조각이 엉뚱한 자리에 들어가 error 32개가 났다 | 작업을 멈추고 main.dart를 1단계 커밋 상태로 되돌렸다 |
| main.dart 전체 코드(따로 복사한 프로젝트에서 analyze와 test 통과를 확인한 것)를 프롬프트에 넣고 통째로 덮어쓰게 했다. 두 번 보냈지만 두 번 모두 Cline은 완료라고 보고했을 뿐, 파일은 바뀌지 않았다(수정 시각과 내용으로 확인) | gemma4로는 이 파일을 쓰지 못한다고 판단해, 검증해 둔 코드를 직접 main.dart에 넣었다. 그 뒤 `flutter analyze` error 0개, `flutter test` 5개 통과, S21에서 화면 확인 통과 |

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
