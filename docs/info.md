# kbee polymorphic current-mode cell

This text is licensed under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/)
or any later version of that licence. The GDS, LEF, and the circuit they
describe are hardware under [CERN-OHL-W-2.0](https://cern-ohl.web.cern.ch/)
or any later version of CERN-OHL-W.

OSHWA certification: UID \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_

Add the certification number on this line after OSHWA issues it. This page
is what Tiny Tapeout publishes. Do not regenerate the GDS to draw the number
in metal.

The full kbee project (oracle, proofs, and the ASIC sources this cell was
cut from) is [gitlab.com/karoshibee/kbee](https://gitlab.com/karoshibee/kbee).

## How it works

One sky130 cell on the Tiny Tapeout 1×2 analog tile. Six analog pins:

| Pin | Signal |
|-----|--------|
| `ua[0]` | X |
| `ua[1]` | Y |
| `ua[2]` | Lower |
| `ua[3]` | Upper |
| `ua[4]` | Ox |
| `ua[5]` | Oy |

X and Y are binary-format currents, 0 or I. The cell forms S = X + Y.
Lower and Upper are bound currents. The pin current for a bound is the
bound plus half a step, so the nominal codes are exact multiples of I.

- Ordered bounds (Upper − Lower above half a step) put the window bit on
  both outputs. NOR, XOR, and AND are the windows (0, I), (I, 2I), and
  (2I, 3I).
- Bounds within half a step of each other route. The average of the two
  pin currents picks pass (Ox = X, Oy = Y), copy X, or copy Y.
- Inverted bounds (Lower − Upper above half a step) cross the wires:
  Ox = Y, Oy = X.

Both outputs are restored: 0 or one step of current. The digital outputs
are tied to VGND. `ua[6]` and `ua[7]` are unused. There is no VAPWR use.

The on-chip bias sets the step. It does not have to be 50 nA. Bring-up
measures the step and scales every pin current to it.

## How to test

Power the tile from VDPWR (1.8 V) and VGND. Leave the digital inputs
undriven; the digital outputs sit at VGND.

1. Force X = 0 and Y = 0. Force the NOR pin currents, Lower = 0 and
   Upper = I. Both Ox and Oy must source the same high current. That
   high current is the on-chip step. Call it I.
1. With the same X and Y, force the XOR currents (Lower = I, Upper = 2I)
   and the AND currents (Lower = 2I, Upper = 3I). Both outputs must be
   near 0.
1. Sweep the window table in `asic/docs/tt-kbee-cell.md`. Both outputs
   match the table.
1. Equal pin currents 0, I, and 2I are pass, copy X, and copy Y.
   Lower = I and Upper = 0 crosses the wires.
1. A bound may move by almost half a step without the bit flipping. An
   exact gap of half a step, and an exact pin average of half a step or
   one and a half steps, are the edges between codes. Do not use them as
   the test point.

Every forced pin current is a multiple of the measured Ox high from step 1.
