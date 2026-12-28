# APB4 64-bit Timer & 32-bit PWM IP (v2) — RTL, UVM & ASIC Flow

A configurable **APB4-compliant 64-bit Timer & 32-bit PWM IP** designed in Verilog RTL, thoroughly verified with a **SystemVerilog UVM (with RAL & functional coverage)** testbench, and implemented through an **ASIC RTL-to-GDSII flow** (Cadence Genus synthesis & Cadence Innovus PnR on 45nm `gsclib045`).

---

## Key Features

- **APB4 Slave Interface**: 32-bit data bus, 12-bit address bus, 4-bit byte-enable (`tim_pstrb`), deterministic 1-wait-state `tim_pready` handshake, and `tim_pslverr` protection.
- **Dual Operating Modes**:
  - **64-bit Timer Mode (`pwm_en = 0`)**: Free-running 64-bit up-counter (`{TDR1, TDR0}`) with 64-bit compare match (`{TCMP1, TCMP0}`), byte-level counter loading, and automatic reset on falling edge of `timer_en`.
  - **32-bit PWM Mode (`pwm_en = 1`)**: Dedicated 32-bit PWM counter (`TDR0` readback) with programmable period (`TCMP0`) and duty cycle (`TCMP1`), generating `pwm_out` and period-match interrupts.
- **Dual Clock Prescaling Modes**:
  - **Power-of-2 Divider (`div_mode = 0`)**: Programmable `div_val` (`0`–`8`) dividing the clock by $2^{\text{div\_val}}$ (`1` to `256`).
  - **16-bit Linear Prescaler (`div_mode = 1`)**: Programmable `prescaler` (`0x0000`–`0xFFFF`) dividing the clock by `prescaler + 1` (`1` to `65,536`).
- **Interrupt Controller**: Separate W1C (Write-1-to-Clear) status flags for Timer (`tim_int`) and PWM (`pwm_int`) gated by global interrupt enable (`TIER.int_en`).
- **Debug Halt Support**: Hardware `dbg_mode` input paired with software `THCSR.halt_req` / `THCSR.halt_ack` to safely freeze the timer counter during debugging.
- **Error Protection (`PSLVERR`)**: Rejects illegal `div_val > 8` writes and on-the-fly modifications to `div_val`, `div_en`, or `pwm_en` while `timer_en = 1` without corrupting `TCR`.

---

## System Architecture

```mermaid
flowchart LR
    APB["APB4 Bus<br/>(PSEL, PENABLE, PWRITE,<br/>PADDR, PWDATA, PSTRB)"] --> SLV["apb_slave<br/>(1-wait-state PREADY)"]
    SLV -->|"wr_en / rd_en"| REG["register<br/>(APB Reg Bank, PSLVERR,<br/>Interrupts, Debug Halt)"]
    REG -->|"tim_prdata, tim_pslverr,<br/>tim_int, pwm_int"| OUT1["APB & IRQ Outputs"]
    REG -->|"timer_en, div_en, div_mode,<br/>div_val, prescaler, pwm_en, halt_req"| CTRL["counter_control<br/>(Pow2 / 16-bit Prescaler)"]
    CTRL -->|"cnt_en"| CNT["counter<br/>(64-bit Up-Counter)"]
    CTRL -->|"pwm_tick"| PWM["pwm_counter<br/>(32-bit Period & Duty)"]
    CNT -->|"count[63:0]"| REG
    PWM -->|"tdr0_pwm_cnt,<br/>pwm_period_match"| REG
    PWM -->|"pwm_out"| OUT2["PWM Output"]
```

### RTL Modules (`rtl/`)

| Module | File | Responsibility |
| :--- | :--- | :--- |
| `timer_top` | `rtl/timer_top.v` | Top-level wrapper interconnecting APB slave, registers, prescaler, 64-bit counter, and PWM engine |
| `apb_slave` | `rtl/apb_slave.v` | APB4 protocol controller generating 1-wait-state `tim_pready`, `wr_en`, and `rd_en` |
| `register` | `rtl/register.v` | Address decoder, control/compare/status registers, `PSTRB` byte masking, `PSLVERR`, IRQ & halt logic |
| `counter_control` | `rtl/counter_control.v` | Clock divider supporting power-of-2 (`div_val`) and 16-bit linear (`prescaler`) modes |
| `counter` | `rtl/counter.v` | 64-bit up-counter with byte-strobe load and falling-edge `timer_en` clear |
| `pwm_counter` | `rtl/pwm_counter.v` | 32-bit PWM counter comparing against `TCMP0` (period) and `TCMP1` (duty) |

---

## Register Map

All registers are 32-bit aligned with byte-strobe (`tim_pstrb`) write support.

| Offset | Name | Reset Value | Access | Description |
| :--- | :--- | :--- | :--- | :--- |
| `0x000` | **TCR** | `0x0000_0100` | RW | Timer Control Register (`[0] timer_en`, `[1] div_en`, `[2] div_mode`, `[3] pwm_en`, `[11:8] div_val`, `[31:16] prescaler`) |
| `0x004` | **TDR0** | `0x0000_0000` | RW / RO | Lower 32-bit Timer Counter (RW when `pwm_en=0`) / 32-bit PWM Counter (RO when `pwm_en=1`) |
| `0x008` | **TDR1** | `0x0000_0000` | RW | Upper 32-bit Timer Counter (`count[63:32]`) |
| `0x00C` | **TCMP0** | `0xFFFF_FFFF` | RW | Lower 32-bit Compare Value (Timer mode) / PWM Period (PWM mode) |
| `0x010` | **TCMP1** | `0xFFFF_FFFF` | RW | Upper 32-bit Compare Value (Timer mode) / PWM Duty Cycle (PWM mode) |
| `0x014` | **TIER** | `0x0000_0000` | RW | Interrupt Enable Register (`[0] int_en`: gates `tim_int` and `pwm_int`) |
| `0x018` | **TISR** | `0x0000_0000` | RW1C | Interrupt Status Register (`[0] int_st`, `[1] pwm_int_st`) |
| `0x01C` | **THCSR** | `0x0000_0000` | RW / RO | Halt Control & Status (`[0] halt_req` RW, `[1] halt_ack` RO = `halt_req & dbg_mode`) |

---

## Verification Architecture

### UVM Testbench (`tb/`, `apb_vip/`, `regmodel/`, `sequences/`, `testcases/`)

- **APB4 VIP (`apb_vip/` or `vip/`)**: Reusable UVM agent (`apb_driver`, `apb_monitor`, `apb_sequencer`, `apb_transaction`, `apb_configuration`) plus virtual interfaces (`apb_if`, `timer_if`).
- **UVM RAL (`regmodel/`)**: Register Abstraction Layer (`timer_reg_block`, `timer_reg2apb_adapter`, `uvm_reg_predictor`, `apb_reg_extension`) supporting byte-strobe (`PSTRB`) transactions.
- **Reference Model & Scoreboard (`tb/`)**: Cycle-accurate checking of register reads/writes, 64-bit timer counting, PWM waveforms/duty cycles, `PSLVERR`, interrupts, and debug halt behavior.
- **Functional Coverage (`tb/timer_coverage.sv`)**: Six covergroups (`APB_GROUP`, `TCR_GROUP`, `TCMP_GROUP`, `TIER_GROUP`, `TISR_GROUP`, `THCSR_GROUP`) with cross-coverage on divider modes, prescaler ranges, illegal values, W1C status, and halt handshakes.
- **Regression Suite (`sim/`)**: 46 unique UVM testcases across **96 automated regression runs** (`sim/regress.pl` + `sim/regress.cfg`).

#### Regression Summary (`sim/regress.rpt`)
- **Total Runs**: `96`
- **Passed**: `96` (`100%`)
- **Failed**: `0`
- **Runtime**: `2m 34s` (QuestaSim, with code & functional coverage enabled and merged into `IP_MERGE.ucdb`)

---

## ASIC Implementation Results (45nm `gsclib045`)

### Logic Synthesis — Cadence Genus (`synth/`)
Target clock: **200 MHz (`5.0 ns` period)** | Corner: `PVT_0P9V_125C`

| Metric | Result |
| :--- | :--- |
| **Worst Negative Slack (WNS)** | `+0.929 ns` (`+928.9 ps`) |
| **Total Negative Slack (TNS)** | `0.000 ns` (`0` violating paths) |
| **Total Cell Area** | `3,399.138 µm²` |
| **Instance Count** | `1,260` leaf cells (`206` sequential, `1,054` combinational) |
| **Total Power** | `0.146 mW` (`76.35 nW` leakage, `128.60 µW` internal, `17.42 µW` switching) |

### Physical Design (PnR) — Cadence Innovus (`pnr/`)
Automated 6-stage TCL flow (`01_init.tcl` → `06_signoff.tcl`) covering floorplanning, power grid, placement, CTS, routing, parasitic extraction (SPEF), and signoff verification:

- **DRC Verification**: `0` violations (`pnr/reports/drc.rpt`)
- **Connectivity Check**: `0` errors / `0` warnings (`pnr/reports/connectivity.rpt`)
- **Glitch Violations**: `0`

---

## Screenshots & Results

<img width="1093" height="681" alt="image" src="https://github.com/user-attachments/assets/caad2e74-92c5-4951-b57c-fec0dd6e0c3b" />

<img width="1185" height="566" alt="image" src="https://github.com/user-attachments/assets/115521a3-a3c7-448f-9ae8-55dfa6d259dd" />

---

## Directory Structure

```text
.
├── rtl/            # Verilog RTL source files (timer_top, apb_slave, register, counter_control, counter, pwm_counter)
├── apb_vip/        # APB4 UVM Verification IP (agent, driver, monitor, sequencer, interfaces)
├── regmodel/       # UVM Register Abstraction Layer (RAL) & APB adapter
├── sequences/      # Reusable UVM sequences (Timer, PWM, Halt, Unmapped address)
├── tb/             # UVM environment, scoreboard, reference model, functional coverage, top testbench
├── testcases/      # 46 UVM testcases covering Timer, PWM, RAL, PSTRB, PSLVERR, Halt, and IRQ
├── sim/            # QuestaSim Makefile, compile lists, Perl regression runner (regress.pl), and reports
├── synth/          # Cadence Genus synthesis Makefile, SDC/TCL scripts, netlist, and QoR reports
└── pnr/            # Cadence Innovus Place & Route Makefile, TCL scripts, signoff reports, and outputs
```

---

## How to Run

### UVM Simulation & Regression (QuestaSim)
```bash
cd sim

# Compile RTL and UVM testbench (with coverage enabled)
make build

# Run a single testcase
make run TESTNAME=timer_cnt_div4_test

# Run the full 96-test regression suite
perl regress.pl -f regress.cfg

# Merge UCDB coverage databases & view in GUI
make cov_merge
make cov_gui TESTNAME=IP_MERGE

# Open waveform viewer
make wave
```

### Logic Synthesis (Cadence Genus)
```bash
cd synth
make synth   # Batch synthesis (generates netlist, SDC, and QoR/timing/area/power reports)
make view    # Open synthesized netlist in Genus GUI
```

### Physical Design / PnR (Cadence Innovus)
```bash
cd pnr
make run_batch   # Execute full Init -> Floorplan -> Place -> CTS -> Route -> Signoff flow
```

---

## Author

- **Phan Le Minh** — [GitHub](https://github.com/PhanLeMinh)
