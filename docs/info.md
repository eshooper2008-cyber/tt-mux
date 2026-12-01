<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the combined size of all images must be less than 1 MB.
-->

## How it works

This project is a 4:1 multiplexer. It has four data inputs (A, B, C and D) and two select inputs (SEL1 and SEL0). The select inputs choose which data input is copied to the output:

| SEL1 | SEL0 | OUT |
|------|------|-----|
| 0    | 0    | A   |
| 0    | 1    | B   |
| 1    | 0    | C   |
| 1    | 1    | D   |

The design is purely combinational logic, so it does not use the clock or reset. The unused outputs are tied to 0.

## How to test

1. Set A–D (`ui[0]`–`ui[3]`) to any pattern using the DIP switches, for example A=1, B=0, C=1, D=0.
2. Set SEL1/SEL0 (`ui[5]`, `ui[4]`) to 00, 01, 10 and 11 in turn.
3. Check that the output `uo[0]` matches the selected input each time.

## External hardware

None. The DIP switches and LEDs on the Tiny Tapeout demo board are enough.
