# RV32I SoC 통합 공유 패키지 (CPU + RAM + GPO + GPI + GPIO + FND + UART)

팀원들이 만든 CPU(IR_PC 수정본), FND, UART와 GPIO, 그리고 GPO/GPI를 **`rv32i_top` 하나로 통합**한 패키지입니다.
Vivado 시뮬레이션 **ALL PASS** 확인 (보드 테스트는 아직).

## 파일 구성

```text
rv32i_soc_공유/
├── README.md                    빠른 참고 & 핵심 주의사항
├── RV32I_SOC_GUIDE.md             블록 구조, 주소 맵, Vivado 순서, 검증 결과  ← 먼저 읽으세요
├── rtl/                         Design Sources (13개)
│   ├── rv32i_top.sv             통합 top
│   ├── rv32i_cpu.sv, rv32i_control_unit.sv, rv32i_datapath.sv   CPU (IR_PC 수정본, 원본 그대로)
│   ├── rv32i_pkg.sv             opcode / ALU / 상태 정의
│   ├── apb_requester.sv         CPU ↔ APB 버스 (주소 디코더 + mux)
│   ├── apb_data_mem.sv          RAM (0x1000_0000)
│   ├── instr_rom.sv             명령어 ROM (1024 word, rv32i_instr.mem 읽음)
│   ├── apb_gpo.sv, apb_gpi.sv   GPO (LD0~7) · GPI (SW0~7, SW1:0 = 모드 선택)
│   ├── apb_gpio.sv              GPIO (원본 그대로)
│   ├── fnd_controller.sv        FND (원본 그대로)
│   └── apb_uart.sv              UART (원본 그대로)
├── tb/
│   ├── tb_top.sv                통합 testbench (GPIO, FND, UART 8개 항목)
│   └── rv32i_instr.mem          통합 테스트 프로그램 (시뮬레이션용)
├── firmware/
│   ├── rv32i_soc.c              통합 펌웨어 (팀원 수정본 : SW1:0 로 모드 4개 선택)
│   └── rv32i_instr.mem          위 C 앱 컴파일 기계어 hex (541 instructions, 보드용)
└── xdc/
    └── rv32i_top_pins.xdc       clk, rst, GPO, GPI, GPIO, FND, UART 핀
```

## 빠른 참고

| 항목 | 값 |
| :--- | :--- |
| **top 모듈** | `rv32i_top` |
| **보드** | Basys-3 `xc7a35tcpg236-1`, 100 MHz |
| **리셋** | `rst` = BTNC (`U18`, 누르면 1) → 내부 `rst_n = ~rst` |
| **연결된 장치** | RAM(`PSELx[0]`), GPO(`[1]`), GPI(`[2]`), GPIO(`[3]`), FND(`[4]`), UART(`[5]`) — 6개 전부 |
| **명령어 ROM** | 1024 word, `$readmemh("rv32i_instr.mem")` |
| **빌드 옵션** | `-O1 -march=rv32i -mabi=ilp32` (`*`, `/`, `%`, 문자열 상수 사용 금지) |

## 먼저 알아둘 것

1. **ROM 파일 이름은 `rv32i_instr.mem`** (팀원 `instr_rom.sv` 수정본 기준): 시뮬레이션은 `tb/rv32i_instr.mem`, 보드는 `firmware/rv32i_instr.mem`을 넣으세요. 이름이 같으니 **둘 중 하나만** 프로젝트에 넣어야 합니다.
2. **시뮬레이션 시간 1ms**: UART 9600bps 테스트 때문에 약 996µs에 끝납니다. `xsim.simulate.runtime = 1ms`
3. **top과 APB 쪽은 새로 맞춘 버전**: `rv32i_top`, `apb_requester`, `apb_data_mem`, `instr_rom`, `rv32i_pkg`는 수업 파일(`RV32I_TOP`, `APB_REQUESTER`, `INSTRUCTION_MEM`)이 아니라 팀원 모듈에 맞춰 새로 만든 것입니다. CPU·FND·UART·GPIO는 받은 파일 그대로입니다.
4. **GPO/GPI 연결 완료**: 펌웨어 구조체(GPO: DDR·ODR, GPI: DDR·IDR)에 맞춰 만든 `apb_gpo` / `apb_gpi` 를 붙였습니다. GPI 의 SW1:0 으로 모드를 고르고, **LED blink 는 GPIO 로** 합니다 → 보드에서 **SW0·SW1 내리고 SW8~11 올리기** → LD8~11 깜빡임 (가이드 5·6장).

자세한 내용은 [RV32I_SOC_GUIDE.md](./RV32I_SOC_GUIDE.md)를 참고하세요.
