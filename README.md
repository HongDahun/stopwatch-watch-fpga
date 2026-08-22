# Stopwatch + Watch on FPGA (Basys3)

Verilog HDL로 스톱워치와 시계를 결합한 디지털 타이머 시스템을 설계하고, Basys3(Xilinx Artix-7) FPGA 보드에 다운로드하여 실물 검증까지 완료한 2인 팀 프로젝트 (한승훈, 홍다훈 · 2026.04.16 ~ 2026.04.20).

100MHz 시스템 클럭을 분주해 100Hz(0.01초) 틱을 생성하고, 버튼 채터링 노이즈를 제거하며, 4자리 7-Segment(FND)를 동적으로 구동하는 것을 핵심 목표로 설계했다.

**본인(홍다훈) 담당**: 동기식 클럭 분주기, 8비트 시프트 레지스터 기반 디바운스 필터, 버튼 라우터 로직, Datapath 카운터 연산부, 일시정지 예외처리 구현.

## 핵심 설계: Control/Datapath 분리 + Moore FSM

기능 구현 위주의 단일 블록 코딩에서 벗어나, Control Unit과 Datapath를 분리하고 모듈 간 인터페이스를 명확히 하는 구조로 설계했다. 출력 안정성이 필수인 카운터 제어는 Moore Machine으로, 사용자 입력에 즉각 반응해야 하는 부분은 클럭 지연 없는 조합논리로 구성해 안정성과 반응 속도의 트레이드오프를 최적화했다.

### Stopwatch Control Unit (`sw_cntl.v`) — 4-state Moore FSM

| 상태 | 동작 |
|---|---|
| STOP | 대기/정지. 이 상태에서만 `i_mode` 입력으로 카운팅 방향 변경 가능 |
| RUN | `i_run_stop` 입력 시 진입, `o_run_stop=1`로 연산부 클럭 분주기 활성화 |
| CLEAR | `i_clear` 입력 시 1 tick만 진입, 모든 레지스터 리셋 후 STOP 복귀 |
| MODE | `i_mode` 입력 시 1 tick만 진입, Up/Down 카운트 모드 토글 후 STOP 복귀 |

### Stopwatch Datapath (`sw_data.v`) — 양방향 Ripple Carry Counter

- `tick_gen_100hz`: `i_run_stop` 활성 시에만 100MHz를 100만 분주해 정확히 100Hz(0.01초) 틱 생성
- msec → sec → min → hour 4단 모듈을 리플 구조로 연결, 하위 모듈의 `o_tick`이 상위 모듈의 `i_tick`으로 전달
- Up-count: 최댓값 도달 시 0으로 롤오버 + 상위로 Carry 전달 / Down-count: 0 도달 시 최댓값으로 언더플로우 + 상위로 Borrow 전달

### Watch Control Unit (`w_cntl.v`) — 4-state Moore FSM

NORMAL / SET_SEC / SET_MIN / SET_HOUR 상태를 `i_btnL`/`i_btnR`로 좌우 탐색하며 전환. 슬라이드 스위치가 스톱워치 모드를 가리키면 비동기 리셋처럼 상태를 강제로 NORMAL에 고정해, 시계 설정 모드로 잘못 진입하는 것을 원천 차단.

### Watch Datapath (`w_data.v`) — Ripple Carry Chain + Global Pause

- msec(MOD 100) → sec(MOD 60) → min(MOD 60) → hour(MOD 24, INIT_VAL=12) 순차 캐리
- 설정 모드 진입 시 최하위 msec 카운터의 자동 틱을 강제 차단하고 사용자 버튼(`i_btnU`/`i_btnD`)에만 반응하도록 해, 시간 설정 중 전체 흐름을 완전히 동결(Global Pause)

### Debounce Filter (`input_controller.v`)

기계식 스위치 채터링을 제거하기 위해 8비트 시프트 레지스터로 특정 시간 동안 논리 레벨이 유지될 때만 유효 입력으로 판정. `button_router`가 슬라이드 스위치 상태에 따라 버튼 입력을 Stopwatch/Watch 중 활성 블록으로 분배.

## 시뮬레이션 검증

Testbench(`tb_stopwatch_watch.v`, `tb_watch_control_unit.v`, `tb_watch_datapath.v`)로 아래 시나리오를 파형 검증했다.

- 시계 설정 모드 진입/좌우 탐색, 분 설정 중 `btnD` 언더플로우(0→59 롤백) 정상 동작
- 스톱워치 Run/Pause/Up↔Down 모드 전환/Clear 초기화 전 구간 정상 동작
- 설정 완료 후 NORMAL 복귀 시 100Hz 틱 기준으로 시계 카운팅 재개

## 트러블슈팅

| 문제 | 원인 | 해결 |
|---|---|---|
| 시계 설정 버튼 입력 시 스톱워치 화면의 Dot가 제멋대로 이동 | `dot_mapper`가 현재 활성 화면(`sw[0]`)을 확인하지 않고 시계 상태(`i_state`)에만 의존 | 디스플레이 모드/해상도 모드를 함께 판단하는 조건부 렌더링 추가 |
| 일시정지 상태에서도 카운터가 계속 증가 | `i_run_stop`, `i_clear`가 모두 거짓인 '일시정지' 케이스에 대한 else 분기 누락 | 일시정지 상태를 명시하는 예외 처리 구문 추가 |

## 설계 사양

| 항목 | 내용 |
|---|---|
| Target Board | Basys3 (Xilinx Artix-7) |
| EDA | Vivado 2020.02 |
| System Clock | 100MHz → 100kHz(FND 구동) / 100Hz(카운터) |
| 입력 | Push Button(제어), Slide Switch(모드 선택) |
| 출력 | 4-Digit 7-Segment Display, LED |
| 제외 범위 | UART/I2C 등 통신, 알람, 스톱워치 랩타임 |

## 폴더 구조

```
stopwatch-watch-fpga/
├── src/
│   ├── top.v                    # top_stopwatch_watch - 최상위 모듈
│   ├── input_controller.v       # 디바운스 필터 + 버튼 라우터
│   ├── sw_cntl.v                 # stopwatch_control_unit (Moore FSM)
│   ├── sw_data.v                 # stopwatch_datapath (양방향 Ripple Counter)
│   ├── w_cntl.v                   # watch_control_unit (Moore FSM)
│   ├── w_data.v                   # watch_datapath (Ripple Carry + Global Pause)
│   ├── fndcntl.v                   # fnd_controller - 7-Segment 동적 구동
│   ├── tb_stopwatch_watch.v        # 통합 테스트벤치
│   ├── tb_watch_control_unit.v
│   └── tb_watch_datapath.v
└── docs/
    ├── final_report.pdf
    ├── presentation.pptx
    ├── schedule.xlsx
    └── devlog/                       # 4.16~4.20 일일 개발 일지
```

## 기술 스택

Verilog HDL, Xilinx Vivado 2020.02, Basys3 (Artix-7 FPGA)

## 참고 문헌

- Digilent, *Basys 3™ FPGA Board Reference Manual*, Document Number: 502-182
- 신경욱, *Verilog HDL 설계: Vivado와 FPGA를 이용한 설계 실습*, 한빛아카데미, 2023
- Xilinx, *Vivado Design Suite User Guide: Logic Simulation (UG900)*
- Xilinx, *Vivado Design Suite User Guide: Using Constraints (UG903)*
