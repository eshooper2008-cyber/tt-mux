![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg) ![](../../workflows/test/badge.svg)

# 4:1 Multiplexer ASIC

A 4:1 multiplexer taken all the way from Verilog to a manufacturable chip layout, using the open-source [Tiny Tapeout](https://tinytapeout.com) flow and the SkyWater 130 nm process.

This is my first ASIC project. I built it to learn the full flow (RTL → synthesis → place and route → signoff) on a small design before porting my 8-bit [CHUMP CPU](https://github.com/eshooper2008-cyber/chump-8bit-cpu) to silicon.

<p align="center">
  <img src="https://eshooper2008-cyber.github.io/tt-mux/gds_render.png" width="520" alt="Rendered layout of the mux chip tile, showing metal routing layers over the standard cells">
  <br>
  <em>The finished layout: one Tiny Tapeout tile (about 167 × 108 µm). <a href="https://eshooper2008-cyber.github.io/tt-mux/">Open it in the 3D viewer</a>.</em>
</p>

---

## What it does

Two select bits choose which of four data inputs is sent to the output.

| SEL1 | SEL0 | OUT |
|:----:|:----:|:---:|
| 0 | 0 | A |
| 0 | 1 | B |
| 1 | 0 | C |
| 1 | 1 | D |

The design is purely combinational (no clock or memory), so the output changes as soon as the inputs do.

## Block diagram

Every Tiny Tapeout project plugs into the same fixed set of chip pins. My top module, `tt_um_eshooper2008_mux`, is an adapter that wires those pins to the mux and ties every unused output to 0.

```mermaid
flowchart LR
    subgraph PINS_IN["Input pins (ui_in)"]
        A["ui[0] → A"]
        B["ui[1] → B"]
        C["ui[2] → C"]
        D["ui[3] → D"]
        S["ui[5:4] → SEL"]
    end
    subgraph TOP["tt_um_eshooper2008_mux"]
        MUX["mux<br/>4:1 multiplexer"]
        ZERO["unused outputs<br/>tied to 0"]
    end
    A --> MUX
    B --> MUX
    C --> MUX
    D --> MUX
    S --> MUX
    MUX --> OUT["uo[0] → OUT"]
    ZERO --> UNUSED["uo[7:1], uio_out, uio_oe"]
```

| Pin | Signal | Direction |
|---|---|---|
| `ui[0]`–`ui[3]` | A, B, C, D | input |
| `ui[4]`, `ui[5]` | SEL0, SEL1 | input |
| `uo[0]` | OUT | output |
| everything else | unused, driven to 0 | — |

## Gate-level design

Synthesised to basic logic gates, the mux becomes 6 AND gates, 3 OR gates and 2 inverters. Each data input is ANDed with one half of the select code, and the OR gates combine the results:

<p align="center">
  <img src="docs/images/mux_gates.svg" width="700" alt="Gate-level schematic of the 4:1 mux: inverters on the two select bits, AND gates gating each input, and OR gates combining them into the output">
</p>

On the real chip, the synthesis tool does even better. The SkyWater 130 nm standard-cell library already contains a dedicated 4-input mux cell, so the whole design maps to **a single `sky130_fd_sc_hd__mux4_2` cell**.

## From Verilog to silicon

The GitHub Actions workflow runs the complete open-source ASIC flow ([LibreLane](https://github.com/librelane/librelane)) on every push:

```mermaid
flowchart LR
    RTL["Verilog<br/>src/project.v"] --> SYN["Synthesis<br/>Yosys"]
    SYN --> FP["Floorplan<br/>tile, power, pins"]
    FP --> PL["Placement"]
    PL --> RT["Routing<br/>metal layers"]
    RT --> SO["Signoff<br/>DRC · LVS · timing"]
    SO --> GDS["GDS layout<br/>ready to fabricate"]
```

| Stage | What happens |
|---|---|
| **Synthesis** | Verilog is turned into a netlist of real SkyWater 130 nm logic cells. |
| **Floorplan** | The tile area, power rails and pin positions are set up. |
| **Placement** | Each cell is given a physical location on the silicon. |
| **Routing** | Metal wires are drawn to connect the cells. |
| **Signoff** | DRC checks the manufacturing rules, LVS checks the layout matches the netlist, and STA checks timing. |

### Final layout contents

| Cell type | Count | Purpose |
|---|---:|---|
| `mux4_2` | 1 | the actual mux logic |
| `conb_1` | 23 | constant 0 drivers for the unused outputs |
| `buf_2`, `clkdlybuf4s25_1` | 7 | buffers added by the tools |
| `tapvpwrvgnd_1` | 225 | substrate and well taps |
| `decap_3`, `fill_1`, `fill_2` | 4,414 | decoupling capacitors and filler for empty space |

The logic uses a tiny fraction of the tile. Almost everything else in the layout is filler that keeps the silicon manufacturable.

## Verification

The design is checked twice on every push, with the same [cocotb](https://www.cocotb.org/) test:

1. **RTL simulation:** my Verilog as written.
2. **Gate-level simulation:** the synthesised netlist of real SkyWater cells, with power pins connected.

The test is exhaustive. It steps through all 4 select values × all 16 data patterns (64 cases) and checks that all 8 output pins match the expected value, which also proves the unused outputs stay at 0.

## Repository layout

```
src/project.v     the mux and the Tiny Tapeout top module
test/tb.v         testbench wrapper that holds the design for simulation
test/test.py      cocotb test (all 64 input combinations)
info.yaml         project settings and pinout
docs/info.md      datasheet text
```

## Running the tests locally

```bash
pip install -r test/requirements.txt   # also needs Icarus Verilog
cd test
make
```

## What's next

Porting my 8-bit [CHUMP CPU](https://github.com/eshooper2008-cyber/chump-8bit-cpu) from FPGA to this same flow.

## Built with

- [Tiny Tapeout](https://tinytapeout.com) — shared-chip tapeout program
- [LibreLane](https://github.com/librelane/librelane) — RTL-to-GDS flow
- [SkyWater SKY130 PDK](https://github.com/google/skywater-pdk) — open-source 130 nm process
- [cocotb](https://www.cocotb.org/) and [Icarus Verilog](https://steveicarus.github.io/iverilog/) — simulation and testing
