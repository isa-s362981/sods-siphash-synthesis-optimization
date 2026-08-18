# Synthesis and Optimization of a SipHash Core

University team project for the **Synthesis and Optimization of Digital Systems** course at Politecnico di Torino.

The project studies logic synthesis and power/performance optimization of a `siphash_core` design using Synopsys Design Compiler and PrimeTime with a 65 nm standard-cell technology setup.

## Authors

- Amirsina Sahraei — s364585
- Isa Hasanli — s362981
- Yasmin Irmak Corapci — s360851

## Project Overview

The work is organized into four exercises:

1. **Baseline synthesis** — establish area, timing and power figures with a 2.5 ns clock period.
2. **Clock-gating optimization** — reduce unnecessary switching activity in idle registers.
3. **Clock gating + Multi-VT optimization** — combine clock gating with LVT/SVT/HVT cell assignment to reduce leakage while meeting timing.
4. **Custom PrimeTime report** — analyze timing paths and classify the cell area on each path by threshold-voltage group.

## Main Results

| Configuration | Area (um^2) | Slack (ns) | Leakage Power (mW) | Dynamic Power (mW) |
|---|---:|---:|---:|---:|
| Baseline | 17119.44 | 0.000680 | 0.00491 | 0.7587 |
| Clock gating | 14382.16 | 0.00 | 0.003856 | 0.7104 |
| Clock gating + Multi-VT | 15251.60 | 0.00 | 0.001009 | 0.5457 |

For the Multi-VT implementation, the reported cell distribution was:

- **LVT:** 12.62%
- **SVT:** 6.42%
- **HVT:** 80.96%

The final implementation used a large proportion of HVT cells on non-critical paths to reduce leakage while reserving faster cells for timing-critical logic.

## Repository Structure

```text
sods-siphash-synthesis-optimization/
├── README.md
├── AUTHORS.md
├── NOTICE.md
├── .gitignore
├── rtl/
│   └── siphash_core/
│       ├── src/
│       │   └── siphash_core.v
│       ├── tb/
│       │   └── tb_siphash_core.v
│       └── sdc/
│           └── siphash_core.sdc
├── exercise_1_baseline/
│   ├── synthesis.tcl
│   ├── pt_analysis.tcl
│   ├── siphash_core.sdc
│   ├── synopsys_dc.setup
│   └── synopsys_pt.setup
├── exercise_2_1_clock_gating/
│   ├── synthesis.tcl
│   ├── pt_analysis.tcl
│   ├── siphash_core.sdc
│   ├── synopsys_dc.setup
│   └── synopsys_pt.setup
├── exercise_2_2_clock_gating_multivt/
│   ├── synthesis.tcl
│   ├── pt_analysis.tcl
│   ├── siphash_core.sdc
│   ├── synopsys_dc.setup
│   └── synopsys_pt.setup
├── exercise_3_custom_report/
│   └── custom_report.tcl
├── reference_constraints/
│   └── siphash_core_2ns.sdc
└── report/
    └── Synthesis_report.pdf
```

## Exercise 1 — Baseline Synthesis

The baseline uses a **2.5 ns clock period** in the reported experiment, with timing constraints for clock uncertainty, transition, latency, input/output delays and output transition. The baseline synthesis script performs standard compile and incremental optimization, while PrimeTime is used to report timing, area and power.

## Exercise 2.1 — Clock Gating

The synthesis flow configures integrated clock gating with a minimum gated-register width of 8 and a maximum fanout of 32, then runs `compile_ultra -gate_clock` followed by incremental optimization.

The goal is to reduce switching activity and power while still satisfying the timing requirement.

## Exercise 2.2 — Clock Gating + Multi-VT

The Multi-VT flow extends the clock-gated implementation by making LVT, SVT and HVT standard-cell libraries available to Design Compiler and PrimeTime. Threshold-voltage groups are defined and the synthesis tool is allowed to select cells based on timing and power requirements.

## Exercise 3 — Custom PrimeTime Report

The custom Tcl procedure collects timing paths for either minimum or maximum delay analysis. For each path it records:

- endpoint
- slack
- LVT cell area
- SVT cell area
- HVT cell area

The results are sorted according to LVT area and printed as a compact report.

## RTL and Testbench

The repository includes the `siphash_core` Verilog RTL and its testbench used as the design under analysis. Their original Secworks copyright and redistribution notice are preserved in the source files. The student project contribution is the synthesis, optimization, analysis and reporting flow built around this design.

## Tools and Technologies

- Verilog
- Tcl
- Synopsys Design Compiler
- Synopsys PrimeTime
- Static Timing Analysis
- SDC constraints
- Clock gating
- Multi-VT optimization
- Power analysis
- 65 nm standard-cell technology flow

## Reproducibility Note

The RTL, testbench, SDC constraints and synthesis/analysis scripts are included. Running the complete flow still requires access to the Synopsys tools and the proprietary ST 65 nm technology libraries referenced by the setup files. Those proprietary libraries are not included.

The final report uses a 2.5 ns baseline constraint. A separately supplied 2 ns SDC file is kept under `reference_constraints/` for traceability but is not the constraint used for the reported baseline results.

## Academic Attribution

This was a **team project**. Some Tcl/setup files retain headers identifying Politecnico di Torino / DAUIN EDA Group and Valentino Peluso as the original course-material author. Those headers are intentionally preserved. See `NOTICE.md`.
