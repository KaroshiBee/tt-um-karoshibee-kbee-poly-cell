![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg)

# kbee polymorphic current-mode cell

One sky130 analog leaf for [Tiny Tapeout](https://tinytapeout.com). Two binary-format currents go in, two restored binary-format currents come out, and two bound currents choose the function.

The page Tiny Tapeout publishes is [docs/info.md](docs/info.md). The oracle, the spice decks, and the sources this GDS was cut from are at [gitlab.com/karoshibee/kbee](https://gitlab.com/karoshibee/kbee).

## What it is

X and Y are currents of 0 or one step, I. The cell forms the carry-free sum S = X + Y, so S is 0, 1, or 2. S = 1 does not record which input was hot. Lower and Upper select one of three behaviours. Both outputs are restored to 0 or I, so they can drive another cell's inputs.

- **Window.** When Upper sits more than half a step above Lower, both outputs carry the same bit: 1 when the mathematical bounds satisfy Lower < S < Upper. The nominal windows are NOR (S = 0), XOR (S = 1), and AND (S = 2). A wider ordered pair is still a window, and it asserts for every code inside it.
- **Route.** When the two pin currents are within half a step of each other, their average picks pass (Ox = X, Oy = Y), copy X onto both outputs, or copy Y onto both outputs.
- **Cross.** When Lower sits more than half a step above Upper, the wires swap: Ox = Y and Oy = X. Any clearly inverted pair does the same swap.

The bound pins carry (mathematical bound + 0.5)·I. A NOR lower bound of −0.5·I is then a pin current of 0. The leaf adds that same half step to S before the window compare, so the inequality is unchanged. The route code is read from the average of the pin currents, not from the mathematical average.

| Mode | Pin Lower | Pin Upper | Outputs |
|------|-----------|-----------|---------|
| NOR | 0 | I | both 1 when S = 0 |
| XOR | I | 2I | both 1 when S = 1 |
| AND | 2I | 3I | both 1 when S = 2 |
| Pass | 0 | 0 | Ox = X, Oy = Y |
| Copy X | I | I | both = X |
| Copy Y | 2I | 2I | both = Y |
| Cross | I | 0 | Ox = Y, Oy = X |

| X | Y | S | NOR | XOR | AND | Pass | Copy X | Copy Y | Cross |
|---|---|---|-----|-----|-----|------|--------|--------|-------|
| 0 | 0 | 0 | 1 | 0 | 0 | 0, 0 | 0, 0 | 0, 0 | 0, 0 |
| 1 | 0 | 1 | 0 | 1 | 0 | 1, 0 | 1, 1 | 0, 0 | 0, 1 |
| 0 | 1 | 1 | 0 | 1 | 0 | 0, 1 | 0, 0 | 1, 1 | 1, 0 |
| 1 | 1 | 2 | 0 | 0 | 1 | 1, 1 | 1, 1 | 1, 1 | 1, 1 |

NOR, XOR, and AND are the bit written to both Ox and Oy. The other columns are (Ox, Oy).

This shuttle is that one leaf: analog tile 1×2, six analog pins, no clock. A mesh of these cells is later work in the upstream project.

## How it is implemented

The circuit is `gds/tt_um_karoshibee_kbee_poly_cell.gds`, with the LEF beside it. [`src/project.v`](src/project.v) is the Tiny Tapeout port stub. It names `tt_um_karoshibee_kbee_poly_cell` and ties the digital outputs off. Power is VDPWR at 1.8 V and VGND. The cell does not use VAPWR.

| Pin | Signal | Role |
|-----|--------|------|
| `ua[0]` | X | force, 0 or I |
| `ua[1]` | Y | force, 0 or I |
| `ua[2]` | Lower | force, bound pin current |
| `ua[3]` | Upper | force, bound pin current |
| `ua[4]` | Ox | sense, restored 0 or I |
| `ua[5]` | Oy | sense, restored 0 or I |

`ua[6]` and `ua[7]` are open. Digital inputs are unused. Digital outputs are tied to VGND in the GDS.

An on-die bias sets the unit at half a step. Copies of that unit build the half-step, one-step, and three-step references. The layout was drawn for I = 50 nA. The bias is what bring-up measures, and every forced current is scaled to that measured step.

The signal path:

1. X and Y each end on a diode. A copy of each is mirrored and added onto a sum diode, together with a half-step pedestal.
2. Each operand is compared with half a step, which recovers its binary bit.
3. Copies of Lower and Upper pick the mode. Upper above Lower by more than half a step is window. The reverse is cross. Otherwise the cell routes, and the sum of the two bound currents is compared with I and with 3I to choose pass, copy X, or copy Y.
4. In window mode the pedestal sum is compared with both bound copies. The bit is 1 only while the sum is strictly inside the window, and that bit is driven on both outputs.
5. Minimum-length CMOS gates combine the mode bits with the operand bits.
6. Each output is a switched mirror of a restored one-step reference, so a high is a fresh copy of I.

Devices that copy current are long channel, 0.42 µm by 4 µm, so a mirror stays near one-to-one. The comparators are strict greater-than. Nominal codes sit half a step inside those cuts.

## How to test

GitHub Actions run Tiny Tapeout's custom-GDS precheck and publish [docs/info.md](docs/info.md). Analog behaviour is not in `src/project.v`, so a cocotb run of this repository does not exercise the cell. The 28 nominal cases (four input pairs, across the three windows, three routes, and the cross) were checked in ngspice at tt, ss, and ff, on the schematic and on the extracted layout, before this GDS was frozen. Re-running that signoff is documented in the upstream project.

On silicon, power the tile from VDPWR (1.8 V) and VGND. Leave the digital inputs undriven. The digital outputs sit at VGND.

1. Force X = 0 and Y = 0, and the NOR pin currents Lower = 0 and Upper = I. Both Ox and Oy must source the same high current. That high current is the on-chip step. Call it I, and scale every later force to it.
2. With the same X and Y, force the XOR currents (Lower = I, Upper = 2I) and the AND currents (Lower = 2I, Upper = 3I). Both outputs must sit near 0.
3. Sweep the table above. Both outputs match the row.
4. Equal pin currents 0, I, and 2I are pass, copy X, and copy Y. Lower = I and Upper = 0 crosses the wires.
5. A bound may move by almost half a step and the bit must stay put. An exact gap of half a step, and an exact pin average of half a step or one and a half steps, are the edges between codes. Use the nominal currents above, not those edges.

## License

Same split as the kbee project.

| Part | Paths | License |
|------|-------|---------|
| Software | files outside the hardware and documentation below | [LGPL-3.0-or-later](LICENSE) |
| Hardware | `gds/`, `lef/`, `src/project.v` | [CERN-OHL-W-2.0-or-later](LICENSE-HARDWARE) |
| Documentation | `README.md`, `docs/`, `info.yaml` | [CC BY-SA 4.0](LICENSE-DOCUMENTATION) |
