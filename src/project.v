// SPDX-License-Identifier: CERN-OHL-W-2.0-or-later
// Copyright (c) 2026 Karoshibee LTD
//
// Tiny Tapeout top-port stub for the balanced base-3 cell.
// The analog circuit is the GDS. This file only ties the digital outputs
// off and names the analog pins.
//
// ua[0] X, ua[1] Y, ua[2] Lower, ua[3] Upper, ua[4] Ox, ua[5] Oy.
// ua[6] and ua[7] are unused. Digital outputs are tied to VGND in the GDS.

`default_nettype none

// Module name must match info.yaml top_module.
module tt_um_karoshibee_kbee_poly_cell (
    input  wire       clk,
    input  wire       rst_n,
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    inout  wire [7:0] ua,       // only ua[5:0] are usable on TT
    input  wire       ena,
    input  wire       VDPWR,
    input  wire       VGND
);

  assign uo_out  = 8'b0;
  assign uio_out = 8'b0;
  assign uio_oe  = 8'b0;

  // ua[6]/ua[7] stay undriven in the GDS (analog_pins: 6).
  wire _unused = &{ena, clk, rst_n, ui_in, uio_in, ua[7:0], VDPWR, VGND};

endmodule
